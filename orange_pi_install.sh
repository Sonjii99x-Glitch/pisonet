#!/bin/bash
# PISONET Orange Pi Installation Script
# Run as root on Orange Pi

echo "╔══════════════════════════════════════════╗"
echo "║     PISONET SERVER INSTALLER v1.0        ║"
echo "║     Orange Pi One Edition                ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Updating system...${NC}"
apt update && apt upgrade -y

echo -e "${YELLOW}Step 2: Installing dependencies...${NC}"
apt install -y python3-pip python3-venv python3-libgpiod python3-periphery git vim htop

echo -e "${YELLOW}Step 3: Setting up PISONET directory...${NC}"
mkdir -p /opt/pisonet
cd /opt/pisonet

echo -e "${YELLOW}Step 4: Creating virtual environment...${NC}"
python3 -m venv venv
source venv/bin/activate

echo -e "${YELLOW}Step 5: Installing Python packages...${NC}"
pip install flask flask-cors gunicorn

echo -e "${YELLOW}Step 6: Creating server file...${NC}"
cat > server.py << 'EOF'
from flask import Flask, request, jsonify
from flask_cors import CORS
import json
import os
import time
from datetime import datetime
from threading import Lock, Thread

try:
    from periphery import GPIO
    GPIO_AVAILABLE = True
except ImportError:
    GPIO_AVAILABLE = False
    print("Warning: GPIO library not available. Running in simulation mode.")

app = Flask(__name__)
CORS(app)

DATA_DIR = "/opt/pisonet/data"
os.makedirs(DATA_DIR, exist_ok=True)

SETTINGS_FILE = os.path.join(DATA_DIR, "settings.json")
SALES_FILE = os.path.join(DATA_DIR, "sales.json")
SESSIONS_FILE = os.path.join(DATA_DIR, "sessions.json")

COINS_PER_PESO = 1
SECONDS_PER_PESO = 300
INSERT_TIMEOUT = 60

settings_lock = Lock()
sales_lock = Lock()

class GPIOController:
    def __init__(self):
        self.coin_pin = None
        self.relay_pin = None
        self.coin_count = 0
        self.last_coin_time = 0
        self.running = False
        self.monitor_thread = None
        
        if GPIO_AVAILABLE:
            try:
                self.coin_pin = GPIO('/dev/gpiochip0', 16, 'in')
                self.relay_pin = GPIO('/dev/gpiochip0', 7, 'out')
                self.relay_pin.write(False)
                self.running = True
                self.monitor_thread = Thread(target=self._monitor_coins)
                self.monitor_thread.daemon = True
                self.monitor_thread.start()
                print("GPIO initialized successfully")
            except Exception as e:
                print(f"GPIO initialization failed: {e}")
                self.coin_pin = None
                self.relay_pin = None
    
    def _monitor_coins(self):
        last_state = True
        while self.running:
            try:
                current_state = self.coin_pin.read()
                if not current_state and last_state:
                    current_time = time.time()
                    if current_time - self.last_coin_time > 0.2:
                        self.coin_count += 1
                        self.last_coin_time = current_time
                        print(f"Coin detected! Total: {self.coin_count}")
                last_state = current_state
                time.sleep(0.01)
            except Exception as e:
                print(f"Coin monitoring error: {e}")
                time.sleep(0.1)
    
    def activate_relay(self):
        if self.relay_pin:
            self.relay_pin.write(True)
            print("Relay activated")
    
    def deactivate_relay(self):
        if self.relay_pin:
            self.relay_pin.write(False)
            print("Relay deactivated")
    
    def get_coins(self):
        return self.coin_count
    
    def reset_coins(self):
        self.coin_count = 0
    
    def cleanup(self):
        self.running = False
        if self.monitor_thread:
            self.monitor_thread.join(timeout=1)
        if self.relay_pin:
            self.relay_pin.write(False)
            self.relay_pin.close()
        if self.coin_pin:
            self.coin_pin.close()

gpio = GPIOController()

def load_settings():
    try:
        with open(SETTINGS_FILE, 'r') as f:
            return json.load(f)
    except:
        return {
            "business_name": "PISONET",
            "coins_per_peso": 1,
            "seconds_per_peso": 300,
            "insert_timeout": 60,
            "free_trial_minutes": 0,
            "rates": {"1": 5, "5": 30, "10": 60, "20": 150}
        }

def save_settings(settings):
    with settings_lock:
        with open(SETTINGS_FILE, 'w') as f:
            json.dump(settings, f, indent=2)

def load_sales():
    try:
        with open(SALES_FILE, 'r') as f:
            return json.load(f)
    except:
        return {
            "total_coins": 0,
            "total_revenue": 0,
            "sessions": [],
            "daily_sales": {}
        }

def save_sales(sales):
    with sales_lock:
        with open(SALES_FILE, 'w') as f:
            json.dump(sales, f, indent=2)

def load_sessions():
    try:
        with open(SESSIONS_FILE, 'r') as f:
            return json.load(f)
    except:
        return {}

def save_sessions(sessions):
    with open(SESSIONS_FILE, 'w') as f:
        json.dump(sessions, f, indent=2)

@app.route('/start_coin_session', methods=['POST'])
def start_coin_session():
    global coin_slot_busy, current_client, session_start_time, coins_collected
    
    data = request.get_json()
    client_id = data.get('client_id', 'unknown')
    
    if coin_slot_busy and (time.time() - session_start_time) < INSERT_TIMEOUT:
        return jsonify({
            "status": "busy",
            "message": "Coin slot is currently busy"
        })
    
    coin_slot_busy = True
    current_client = client_id
    session_start_time = time.time()
    coins_collected = 0
    gpio.reset_coins()
    gpio.activate_relay()
    
    save_sessions(load_sessions())
    
    return jsonify({"status": "started"})

@app.route('/coin_status', methods=['GET'])
def coin_status():
    global coins_collected, session_start_time
    
    if coin_slot_busy:
        elapsed = time.time() - session_start_time
        if elapsed > INSERT_TIMEOUT:
            coin_slot_busy = False
            gpio.deactivate_relay()
            return jsonify({"coins": gpio.get_coins(), "done": True})
        
        return jsonify({
            "coins": gpio.get_coins(),
            "done": False,
            "time_remaining": INSERT_TIMEOUT - elapsed
        })
    
    return jsonify({"coins": 0, "done": False})

@app.route('/stop_coin_session', methods=['POST'])
def stop_coin_session():
    global coin_slot_busy, coins_collected, current_client
    
    if not coin_slot_busy:
        return jsonify({"error": "No active session"}), 400
    
    coins = gpio.get_coins()
    gpio.deactivate_relay()
    
    settings = load_settings()
    pesos = coins / settings.get('coins_per_peso', 1)
    seconds = pesos * settings.get('seconds_per_peso', 300)
    
    sales = load_sales()
    sales['total_coins'] = sales.get('total_coins', 0) + coins
    sales['total_revenue'] = sales.get('total_revenue', 0) + pesos
    
    today = datetime.now().strftime('%Y-%m-%d')
    if today not in sales['daily_sales']:
        sales['daily_sales'][today] = {'coins': 0, 'revenue': 0}
    sales['daily_sales'][today]['coins'] += coins
    sales['daily_sales'][today]['revenue'] += pesos
    
    sales['sessions'].append({
        'client_id': current_client,
        'coins': coins,
        'revenue': pesos,
        'time_added': seconds,
        'timestamp': datetime.now().isoformat()
    })
    save_sales(sales)
    
    sessions = load_sessions()
    sessions[current_client] = {
        'time_remaining': seconds,
        'total_coins': coins,
        'status': 'active',
        'last_update': datetime.now().isoformat()
    }
    save_sessions(sessions)
    
    coin_slot_busy = False
    coins_collected = 0
    gpio.reset_coins()
    
    return jsonify({
        "coins": coins,
        "pesos": pesos,
        "seconds": seconds
    })

@app.route('/heartbeat', methods=['POST'])
def heartbeat():
    data = request.get_json()
    client_id = data.get('client_id')
    
    sessions = load_sessions()
    if client_id in sessions:
        sessions[client_id]['last_update'] = datetime.now().isoformat()
        save_sessions(sessions)
        return jsonify({"status": "ok", "session": sessions[client_id]})
    
    return jsonify({"status": "no_session"})

@app.route('/sales', methods=['GET'])
def get_sales():
    return jsonify(load_sales())

@app.route('/settings', methods=['GET', 'POST'])
def settings_endpoint():
    if request.method == 'GET':
        return jsonify(load_settings())
    
    new_settings = request.get_json()
    save_settings(new_settings)
    return jsonify({"status": "saved"})

@app.route('/admin/sessions', methods=['GET'])
def get_sessions():
    return jsonify(load_sessions())

@app.route('/admin/force_lock', methods=['POST'])
def force_lock():
    data = request.get_json()
    client_id = data.get('client_id')
    
    sessions = load_sessions()
    if client_id in sessions:
        sessions[client_id]['status'] = 'locked'
        sessions[client_id]['time_remaining'] = 0
        save_sessions(sessions)
    
    return jsonify({"status": "locked"})

@app.route('/admin/add_time', methods=['POST'])
def add_time():
    data = request.get_json()
    client_id = data.get('client_id')
    seconds = data.get('seconds', 0)
    
    sessions = load_sessions()
    if client_id in sessions:
        sessions[client_id]['time_remaining'] = sessions[client_id].get('time_remaining', 0) + seconds
        sessions[client_id]['status'] = 'active'
        save_sessions(sessions)
    
    return jsonify({"status": "time_added", "new_time": sessions[client_id]['time_remaining']})

if __name__ == '__main__':
    coin_slot_busy = False
    current_client = None
    session_start_time = 0
    coins_collected = 0
    
    print("Starting PISONET Server...")
    print(f"GPIO Available: {GPIO_AVAILABLE}")
    
    try:
        app.run(host='0.0.0.0', port=5000, debug=False, threaded=True)
    finally:
        gpio.cleanup()
EOF

echo -e "${YELLOW}Step 7: Creating data directory...${NC}"
mkdir -p /opt/pisonet/data

# Create default settings
cat > /opt/pisonet/data/settings.json << 'EOF'
{
  "business_name": "PISONET",
  "coins_per_peso": 1,
  "seconds_per_peso": 300,
  "insert_timeout": 60,
  "free_trial_minutes": 0,
  "rates": {
    "1": 5,
    "5": 30,
    "10": 60,
    "20": 150
  }
}
EOF

# Create empty sales file
cat > /opt/pisonet/data/sales.json << 'EOF'
{
  "total_coins": 0,
  "total_revenue": 0,
  "sessions": [],
  "daily_sales": {}
}
EOF

# Create empty sessions file
cat > /opt/pisonet/data/sessions.json << 'EOF'
{}
EOF

echo -e "${YELLOW}Step 8: Setting up systemd service...${NC}"
cat > /etc/systemd/system/pisonet.service << 'EOF'
[Unit]
Description=PISONET Server
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/pisonet
Environment="PATH=/opt/pisonet/venv/bin"
ExecStart=/opt/pisonet/venv/bin/gunicorn -w 1 -b 0.0.0.0:5000 server:app
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable pisonet

echo -e "${YELLOW}Step 9: Setting permissions...${NC}"
chown -R root:root /opt/pisonet
chmod +x /opt/pisonet/venv/bin/*

echo -e "${YELLOW}Step 10: Starting PISONET service...${NC}"
systemctl start pisonet

echo ""
echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  Installation Complete!                  ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
echo ""
echo "Status:"
systemctl status pisonet --no-pager

echo ""
echo "Next steps:"
echo "1. Configure static IP if not already done"
echo "2. Connect hardware (relay, coin slot)"
echo "3. Test with: curl http://localhost:5000/coin_status"
echo "4. Deploy client apps to Windows PCs"
echo ""
echo "Admin Panel:"
echo "- Hotkey: F10"
echo "- Password: 123 (change this!)"
echo ""
echo "Commands:"
echo "  sudo systemctl status pisonet   # Check status"
echo "  sudo journalctl -u pisonet -f   # View logs"
echo "  sudo systemctl restart pisonet  # Restart"
echo ""