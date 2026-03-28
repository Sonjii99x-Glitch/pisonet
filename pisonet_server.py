"""
PISONET Timer & Coin Control System - Orange Pi Server
Flask API server for centralized coin slot and session management
"""

import os
import json
import time
from datetime import datetime, timedelta
from threading import Lock
from functools import wraps
import logging

from flask import Flask, request, jsonify
from flask_cors import CORS

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

app = Flask(__name__)
CORS(app)

# ==================== CONFIGURATION ====================

DATA_DIR = os.path.join(os.path.dirname(__file__), 'pisonet_data')
SESSIONS_FILE = os.path.join(DATA_DIR, 'sessions.json')
SALES_FILE = os.path.join(DATA_DIR, 'sales.json')
SETTINGS_FILE = os.path.join(DATA_DIR, 'settings.json')

# Create data directory if it doesn't exist
os.makedirs(DATA_DIR, exist_ok=True)

# Configuration from environment
COIN_SLOT_TIMEOUT = int(os.getenv('COIN_SLOT_TIMEOUT', 60))
RELAY_GPIO_PIN = int(os.getenv('RELAY_GPIO_PIN', 17))
COIN_DETECT_GPIO_PIN = int(os.getenv('COIN_DETECT_GPIO_PIN', 27))
COIN_VALUE = int(os.getenv('COIN_VALUE', 15))  # pesos per minute

# ==================== GLOBAL STATE ====================

# Thread-safe locks
coin_slot_lock = Lock()
sessions_lock = Lock()
sales_lock = Lock()

# Coin slot session state
coin_slot_busy = False
current_coin_client = None
coin_session_start = None
coins_collected = 0
coin_session_id = None

# GPIO simulation (can be replaced with real RPi.GPIO)
GPIO_INITIALIZED = False
try:
    import RPi.GPIO as GPIO
    GPIO.setmode(GPIO.BCM)
    GPIO.setup(RELAY_GPIO_PIN, GPIO.OUT)
    GPIO.setup(COIN_DETECT_GPIO_PIN, GPIO.IN)
    GPIO.output(RELAY_GPIO_PIN, GPIO.LOW)  # Relay off by default
    GPIO_INITIALIZED = True
    logger.info("GPIO initialized successfully")
except (ImportError, RuntimeError) as e:
    logger.warning(f"GPIO not available (running on non-Pi system?): {e}")
    GPIO = None


# ==================== INITIALIZATION ====================

def initialize_data_files():
    """Create or load data files"""
    if not os.path.exists(SESSIONS_FILE):
        with open(SESSIONS_FILE, 'w') as f:
            json.dump({}, f)

    if not os.path.exists(SALES_FILE):
        with open(SALES_FILE, 'w') as f:
            json.dump([], f)

    if not os.path.exists(SETTINGS_FILE):
        with open(SETTINGS_FILE, 'w') as f:
            default_settings = {
                'coin_value': COIN_VALUE,
                'session_timeout': 300,
                'coin_slot_timeout': COIN_SLOT_TIMEOUT,
                'system_name': 'PISONET Timer',
                'created_at': datetime.now().isoformat(),
            }
            json.dump(default_settings, f)

    logger.info("Data files initialized")


# ==================== RELAY & GPIO CONTROL ====================

def activate_relay():
    """Turn on the coin slot relay"""
    global GPIO_INITIALIZED
    try:
        if GPIO_INITIALIZED and GPIO:
            GPIO.output(RELAY_GPIO_PIN, GPIO.HIGH)
            logger.info("Relay activated")
        else:
            logger.info("Relay simulated - ON")
    except Exception as e:
        logger.error(f"Error activating relay: {e}")


def deactivate_relay():
    """Turn off the coin slot relay"""
    global GPIO_INITIALIZED
    try:
        if GPIO_INITIALIZED and GPIO:
            GPIO.output(RELAY_GPIO_PIN, GPIO.LOW)
            logger.info("Relay deactivated")
        else:
            logger.info("Relay simulated - OFF")
    except Exception as e:
        logger.error(f"Error deactivating relay: {e}")


def read_coin_pulse():
    """Read coin pulse from GPIO"""
    global GPIO_INITIALIZED
    try:
        if GPIO_INITIALIZED and GPIO:
            state = GPIO.input(COIN_DETECT_GPIO_PIN)
            return state == GPIO.HIGH
        else:
            return False
    except Exception as e:
        logger.error(f"Error reading coin pulse: {e}")
        return False


# ==================== DATA PERSISTENCE ====================

def load_sessions():
    """Load sessions from file"""
    try:
        with open(SESSIONS_FILE, 'r') as f:
            return json.load(f)
    except Exception as e:
        logger.error(f"Error loading sessions: {e}")
        return {}


def save_sessions(sessions):
    """Save sessions to file"""
    try:
        with open(SESSIONS_FILE, 'w') as f:
            json.dump(sessions, f, indent=2)
    except Exception as e:
        logger.error(f"Error saving sessions: {e}")


def load_sales():
    """Load sales records from file"""
    try:
        with open(SALES_FILE, 'r') as f:
            return json.load(f)
    except Exception as e:
        logger.error(f"Error loading sales: {e}")
        return []


def save_sales(sales):
    """Save sales records to file"""
    try:
        with open(SALES_FILE, 'w') as f:
            json.dump(sales, f, indent=2)
    except Exception as e:
        logger.error(f"Error saving sales: {e}")


def record_sale(client_id, coins, duration):
    """Record a sale transaction"""
    with sales_lock:
        sales = load_sales()
        sale_record = {
            'timestamp': datetime.now().isoformat(),
            'client_id': client_id,
            'coins': coins,
            'duration_seconds': duration,
            'amount': coins * COIN_VALUE,
        }
        sales.append(sale_record)
        save_sales(sales)
        logger.info(f"Sale recorded: {sale_record}")


# ==================== SESSION MANAGEMENT ====================

def cleanup_expired_sessions():
    """Remove expired sessions"""
    global coin_slot_busy, current_coin_client, coin_session_start

    with coin_slot_lock:
        if coin_slot_busy and coin_session_start:
            elapsed = time.time() - coin_session_start
            if elapsed > COIN_SLOT_TIMEOUT:
                logger.warning(
                    f"Coin session timeout for {current_coin_client}. "
                    f"Coins collected: {coins_collected}"
                )
                deactivate_relay()
                coin_slot_busy = False
                current_coin_client = None
                coin_session_start = None
                coins_collected = 0


# ==================== ROUTE HANDLERS ====================

@app.before_request
def before_request():
    """Cleanup expired sessions before each request"""
    cleanup_expired_sessions()


@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        'status': 'online',
        'timestamp': datetime.now().isoformat(),
        'version': '1.0.0',
    })


@app.route('/api/start_coin_session', methods=['POST'])
def start_coin_session():
    """
    Start a coin insertion session for a client
    Only one client can use the coin slot at a time
    """
    global coin_slot_busy, current_coin_client, coin_session_start, coins_collected, coin_session_id

    data = request.get_json()
    client_id = data.get('client_id')

    if not client_id:
        return jsonify({
            'status': 'error',
            'message': 'Missing client_id',
        }), 400

    with coin_slot_lock:
        # Check if coin slot is busy
        if coin_slot_busy:
            return jsonify({
                'status': 'busy',
                'message': 'Coin slot is currently busy',
                'current_client': current_coin_client,
            }), 409

        # Start new session
        coin_slot_busy = True
        current_coin_client = client_id
        coin_session_start = time.time()
        coins_collected = 0
        coin_session_id = f"coin_{client_id}_{int(time.time())}"

        # Activate relay to accept coins
        activate_relay()

        logger.info(f"Coin session started for {client_id}")

        return jsonify({
            'status': 'started',
            'session_id': coin_session_id,
            'timeout': COIN_SLOT_TIMEOUT,
            'client_id': client_id,
        }), 200


@app.route('/api/coin_status', methods=['GET'])
def coin_status():
    """
    Get current coin status
    Returns number of coins detected and session status
    """
    global coins_collected, coin_slot_busy

    with coin_slot_lock:
        return jsonify({
            'coins': coins_collected,
            'done': False,
            'busy': coin_slot_busy,
            'current_client': current_coin_client,
            'elapsed': (
                time.time() - coin_session_start
                if coin_slot_busy and coin_session_start
                else None
            ),
        }), 200


@app.route('/api/stop_coin_session', methods=['POST'])
def stop_coin_session():
    """
    Stop the current coin session and finalize the transaction
    """
    global coin_slot_busy, current_coin_client, coin_session_start, coins_collected, coin_session_id

    data = request.get_json()
    client_id = data.get('client_id')

    if not client_id:
        return jsonify({
            'status': 'error',
            'message': 'Missing client_id',
        }), 400

    with coin_slot_lock:
        # Verify the client owns this session
        if current_coin_client != client_id:
            return jsonify({
                'status': 'error',
                'message': 'Client does not own the current coin session',
            }), 403

        if not coin_slot_busy:
            return jsonify({
                'status': 'error',
                'message': 'No active coin session',
            }), 400

        # Finalize session
        coins = coins_collected
        deactivate_relay()

        # Record the sale
        duration = int(time.time() - coin_session_start)
        record_sale(client_id, coins, duration)

        # Clear state
        coin_slot_busy = False
        current_coin_client = None
        coin_session_start = None
        coins_collected = 0

        logger.info(f"Coin session stopped for {client_id}: {coins} coins collected")

        return jsonify({
            'status': 'success',
            'coins': coins,
            'amount': coins * COIN_VALUE,
            'session_id': coin_session_id,
        }), 200


@app.route('/api/heartbeat', methods=['POST'])
def heartbeat():
    """
    Keep-alive heartbeat from clients
    Verifies the server and client connection
    """
    data = request.get_json()
    client_id = data.get('client_id')

    with sessions_lock:
        sessions = load_sessions()
        if client_id not in sessions:
            sessions[client_id] = {
                'first_seen': datetime.now().isoformat(),
                'last_heartbeat': datetime.now().isoformat(),
            }
        else:
            sessions[client_id]['last_heartbeat'] = datetime.now().isoformat()

        save_sessions(sessions)

    return jsonify({
        'status': 'ok',
        'timestamp': datetime.now().isoformat(),
        'client_id': client_id,
    }), 200


@app.route('/api/status', methods=['GET'])
def server_status():
    """
    Get server and system status
    """
    with coin_slot_lock:
        coin_status_info = {
            'busy': coin_slot_busy,
            'current_client': current_coin_client,
            'coins_collected': coins_collected,
        }

    with sessions_lock:
        sessions = load_sessions()

    with sales_lock:
        sales = load_sales()

    total_coins = sum(sale.get('coins', 0) for sale in sales)
    total_revenue = sum(sale.get('amount', 0) for sale in sales)
    today_revenue = sum(
        sale.get('amount', 0)
        for sale in sales
        if sale.get('timestamp', '').startswith(datetime.now().strftime('%Y-%m-%d'))
    )

    return jsonify({
        'status': 'online',
        'timestamp': datetime.now().isoformat(),
        'version': '1.0.0',
        'uptime': int(time.time()),
        'active_clients': len(sessions),
        'active_sessions': len([s for s in sessions.values() if s.get('active')]),
        'coin_slot': coin_status_info,
        'sales': {
            'total_coins': total_coins,
            'total_revenue': total_revenue,
            'today_revenue': today_revenue,
            'transaction_count': len(sales),
        },
    }), 200


@app.route('/api/sales', methods=['GET'])
def get_sales():
    """
    Get sales records with optional filtering
    Query params:
    - days: number of days to look back (default: 1)
    - limit: max records to return (default: 100)
    """
    days = request.args.get('days', 1, type=int)
    limit = request.args.get('limit', 100, type=int)

    cutoff_date = (datetime.now() - timedelta(days=days)).isoformat()

    with sales_lock:
        sales = load_sales()

    filtered_sales = [
        s for s in sales
        if s.get('timestamp', '') >= cutoff_date
    ][-limit:]

    return jsonify({
        'sales': filtered_sales,
        'count': len(filtered_sales),
        'period_days': days,
    }), 200


@app.route('/api/reset', methods=['POST'])
def reset_system():
    """
    DANGEROUS: Reset the entire system (coin slot state, sessions)
    Should only be accessible locally or with authentication
    """
    global coin_slot_busy, current_coin_client, coin_session_start, coins_collected

    # Safety check: only allow from localhost
    if request.remote_addr not in ('127.0.0.1', 'localhost'):
        return jsonify({
            'status': 'error',
            'message': 'Reset only allowed from localhost',
        }), 403

    with coin_slot_lock:
        deactivate_relay()
        coin_slot_busy = False
        current_coin_client = None
        coin_session_start = None
        coins_collected = 0

    logger.warning("System reset triggered")

    return jsonify({
        'status': 'reset',
        'message': 'System reset complete',
    }), 200


# ==================== ERROR HANDLERS ====================

@app.errorhandler(404)
def not_found(error):
    return jsonify({
        'status': 'error',
        'message': 'Endpoint not found',
    }), 404


@app.errorhandler(500)
def internal_error(error):
    logger.error(f"Internal server error: {error}")
    return jsonify({
        'status': 'error',
        'message': 'Internal server error',
    }), 500


# ==================== MAIN ====================

if __name__ == '__main__':
    initialize_data_files()
    logger.info("Starting PISONET Server...")
    logger.info(f"Server running on 0.0.0.0:5000")
    logger.info(f"Coin slot timeout: {COIN_SLOT_TIMEOUT}s")
    logger.info(f"Coin value: ₱{COIN_VALUE}/min")

    try:
        app.run(
            host='0.0.0.0',
            port=5000,
            debug=os.getenv('FLASK_DEBUG', 'False').lower() == 'true',
            threaded=True,
        )
    except KeyboardInterrupt:
        logger.info("Server shutdown requested")
        deactivate_relay()
        if GPIO:
            GPIO.cleanup()
    finally:
        logger.info("PISONET Server stopped")
