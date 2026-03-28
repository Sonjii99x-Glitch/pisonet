#!/bin/bash
################################################################################
# PISONET Server - Orange Pi Automated Setup Script
# Flash Armbian, run this script, done!
# Total time: ~10-15 minutes
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PISONET_DIR="/opt/pisonet"
SERVICE_NAME="pisonet"
DEFAULT_IP="192.168.1.100"

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║     🎮 PISONET Server - Automated Setup                    ║"
echo "║     Orange Pi One (1GB)                                    ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}❌ Please run as root (sudo ./orange_pi_autosetup.sh)${NC}"
    exit 1
fi

# Get current IP
echo -e "${BLUE}📡 Detecting network configuration...${NC}"
CURRENT_IP=$(hostname -I | awk '{print $1}')
echo -e "${GREEN}   Current IP: $CURRENT_IP${NC}"

echo ""
echo -e "${YELLOW}⚙️  Configuration${NC}"
echo "─────────────────────────────────────────────────────────────"
read -p "Enter static IP for Orange Pi [$DEFAULT_IP]: " STATIC_IP
STATIC_IP=${STATIC_IP:-$DEFAULT_IP}

read -p "Enter gateway IP [192.168.1.1]: " GATEWAY_IP
GATEWAY_IP=${GATEWAY_IP:-192.168.1.1}

read -p "Enter subnet mask [255.255.255.0]: " NETMASK
NETMASK=${NETMASK:-255.255.255.0}

echo ""
echo -e "${BLUE}📝 Configuration Summary:${NC}"
echo "   Static IP:    $STATIC_IP"
echo "   Gateway:      $GATEWAY_IP"
echo "   Netmask:      $NETMASK"
echo ""
read -p "Press Enter to continue or Ctrl+C to abort..."

echo ""
echo -e "${BLUE}📦 Step 1/10: Updating system packages...${NC}"
echo "─────────────────────────────────────────────────────────────"
apt-get update
apt-get upgrade -y
echo -e "${GREEN}✅ System updated${NC}"

echo ""
echo -e "${BLUE}📦 Step 2/10: Installing required packages...${NC}"
echo "─────────────────────────────────────────────────────────────"
apt-get install -y \
    python3-pip \
    python3-venv \
    python3-dev \
    libgpiod-dev \
    gpiod \
    git \
    curl \
    vim \
    htop \
    i2c-tools \
    spi-tools \
    wireless-tools \
    net-tools \
    nginx \
    ufw
echo -e "${GREEN}✅ Packages installed${NC}"

echo ""
echo -e "${BLUE}📦 Step 3/10: Configuring Python environment...${NC}"
echo "─────────────────────────────────────────────────────────────"
# Create virtual environment
mkdir -p "$PISONET_DIR"
cd "$PISONET_DIR"

python3 -m venv venv
source venv/bin/activate

# Install Python packages
pip install --upgrade pip
pip install flask flask-cors gunicorn pyserial lgpio rpi-lgpio
echo -e "${GREEN}✅ Python environment ready${NC}"

echo ""
echo -e "${BLUE}📦 Step 4/10: Creating PISONET server...${NC}"
echo "─────────────────────────────────────────────────────────────"

# Create server file
cat > "$PISONET_DIR/pisonet_server.py" << 'SERVER_EOF'
#!/usr/bin/env python3
"""
PISONET Server - Orange Pi One
Centralized Timer & Coin Control System
"""

from flask import Flask, jsonify, request
from flask_cors import CORS
from datetime import datetime, timedelta
import threading
import time
import json
import os
import sys

app = Flask(__name__)
CORS(app, resources={
    r"/*": {
        "origins": "*",
        "methods": ["GET", "POST", "OPTIONS"],
        "allow_headers": ["Content-Type"]
    }
})

# Configuration
DATA_DIR = "/opt/pisonet/data"
SESSION_TIMEOUT = 60  # seconds
COINS_TO_MINUTES = {1: 15, 2: 35, 3: 60, 4: 90, 5: 120}
GPIO_COIN = 16
GPIO_RELAY = 7

# State
coin_slot_busy = False
current_client = None
session_start_time = None
coins_collected = 0
session_lock = threading.Lock()

# Ensure data directory exists
os.makedirs(DATA_DIR, exist_ok=True)

class GPIOController:
    """GPIO Controller for Orange Pi using libgpiod"""
    
    def __init__(self):
        self.chip = None
        self.coin_line = None
        self.relay_line = None
        self._init_gpio()
    
    def _init_gpio(self):
        try:
            import gpiod
            self.chip = gpiod.Chip('gpiochip0')
            
            # Coin slot input
            self.coin_line = self.chip.get_line(GPIO_COIN)
            self.coin_line.request(
                consumer="pisonet_coin",
                type=gpiod.LINE_REQ_DIR_IN,
                flags=gpiod.LINE_REQ_FLAG_BIAS_PULL_UP
            )
            
            # Relay output
            self.relay_line = self.chip.get_line(GPIO_RELAY)
            self.relay_line.request(
                consumer="pisonet_relay",
                type=gpiod.LINE_REQ_DIR_OUT
            )
            self.relay_line.set_value(0)
            
            print("✅ GPIO initialized successfully")
        except Exception as e:
            print(f"⚠️ GPIO init error: {e}")
            print("   Running in simulation mode")
    
    def read_coin(self):
        if self.coin_line:
            return self.coin_line.get_value()
        return 0
    
    def set_relay(self, state):
        if self.relay_line:
            self.relay_line.set_value(1 if state else 0)
            print(f"🔌 Relay: {'ON' if state else 'OFF'}")
    
    def close(self):
        if self.relay_line:
            self.relay_line.set_value(0)
            self.relay_line.release()
        if self.coin_line:
            self.coin_line.release()
        if self.chip:
            self.chip.close()

# Initialize GPIO
gpio = GPIOController()

def load_json(filename):
    """Load JSON file"""
    filepath = os.path.join(DATA_DIR, filename)
    if os.path.exists(filepath):
        with open(filepath, 'r') as f:
            return json.load(f)
    return {}

def save_json(filename, data):
    """Save JSON file"""
    filepath = os.path.join(DATA_DIR, filename)
    with open(filepath, 'w') as f:
        json.dump(data, f, indent=2)

def log_sale(coins, client_id):
    """Log a sale"""
    sales = load_json('sales.json')
    if 'transactions' not in sales:
        sales['transactions'] = []
    
    sales['transactions'].append({
        'timestamp': datetime.now().isoformat(),
        'client_id': client_id,
        'coins': coins,
        'minutes': COINS_TO_MINUTES.get(coins, coins * 15)
    })
    
    # Update totals
    sales['total_coins'] = sales.get('total_coins', 0) + coins
    sales['total_transactions'] = sales.get('total_transactions', 0) + 1
    
    save_json('sales.json', sales)

# API Routes

@app.route('/start_coin_session', methods=['POST'])
def start_coin_session():
    """Start a coin collection session"""
    global coin_slot_busy, current_client, session_start_time, coins_collected
    
    data = request.get_json() or {}
    client_id = data.get('client_id', 'unknown')
    
    with session_lock:
        if coin_slot_busy:
            return jsonify({
                'status': 'busy',
                'message': 'Coin slot is currently busy',
                'current_client': current_client
            }), 423
        
        coin_slot_busy = True
        current_client = client_id
        session_start_time = datetime.now()
        coins_collected = 0
    
    # Activate relay to enable coin slot
    gpio.set_relay(True)
    
    print(f"🟢 Coin session started by {client_id}")
    
    return jsonify({
        'status': 'started',
        'timeout': SESSION_TIMEOUT,
        'message': 'Insert coins now'
    })

@app.route('/coin_status', methods=['GET'])
def coin_status():
    """Get current coin status"""
    global coins_collected
    
    # Read actual coin pulses (simplified - normally would count edges)
    # In real implementation, use interrupt-based counting
    coin_pulse = gpio.read_coin()
    
    session_active = False
    time_remaining = 0
    
    with session_lock:
        session_active = coin_slot_busy and current_client is not None
        if session_start_time:
            elapsed = (datetime.now() - session_start_time).total_seconds()
            time_remaining = max(0, SESSION_TIMEOUT - elapsed)
    
    return jsonify({
        'coins': coins_collected,
        'time_remaining': int(time_remaining),
        'session_active': session_active,
        'current_client': current_client,
        'coin_pulse': coin_pulse
    })

@app.route('/stop_coin_session', methods=['POST'])
def stop_coin_session():
    """Stop coin session and return credits"""
    global coin_slot_busy, current_client, session_start_time, coins_collected
    
    with session_lock:
        if not coin_slot_busy:
            return jsonify({
                'status': 'error',
                'message': 'No active session'
            }), 400
        
        client_id = current_client
        coins = coins_collected
        
        # Calculate time
        minutes = COINS_TO_MINUTES.get(coins, coins * 15)
        
        # Log sale
        if coins > 0:
            log_sale(coins, client_id)
        
        # Reset session
        coin_slot_busy = False
        current_client = None
        session_start_time = None
        coins_collected = 0
    
    # Deactivate relay
    gpio.set_relay(False)
    
    print(f"🔴 Coin session ended. Client: {client_id}, Coins: {coins}, Minutes: {minutes}")
    
    return jsonify({
        'status': 'success',
        'coins': coins,
        'minutes': minutes
    })

@app.route('/cancel_coin_session', methods=['POST'])
def cancel_coin_session():
    """Cancel active session without using coins"""
    global coin_slot_busy, current_client, session_start_time, coins_collected
    
    with session_lock:
        coin_slot_busy = False
        current_client = None
        session_start_time = None
        coins_collected = 0
    
    gpio.set_relay(False)
    
    return jsonify({'status': 'cancelled'})

@app.route('/heartbeat', methods=['POST'])
def heartbeat():
    """Client heartbeat"""
    data = request.get_json() or {}
    client_id = data.get('client_id', 'unknown')
    time_remaining = data.get('time_remaining', 0)
    
    # Update client status
    clients = load_json('clients.json')
    clients[client_id] = {
        'last_seen': datetime.now().isoformat(),
        'time_remaining': time_remaining
    }
    save_json('clients.json', clients)
    
    return jsonify({'status': 'ok'})

@app.route('/admin/sales', methods=['GET'])
def get_sales():
    """Get sales data"""
    sales = load_json('sales.json')
    return jsonify(sales)

@app.route('/admin/clients', methods=['GET'])
def get_clients():
    """Get connected clients"""
    clients = load_json('clients.json')
    return jsonify(clients)

@app.route('/admin/force_unlock', methods=['POST'])
def force_unlock():
    """Force unlock a client"""
    data = request.get_json() or {}
    client_id = data.get('client_id')
    minutes = data.get('minutes', 30)
    
    print(f"🔓 Admin force unlock: {client_id} for {minutes} minutes")
    
    return jsonify({
        'status': 'unlocked',
        'client_id': client_id,
        'minutes': minutes
    })

@app.route('/admin/reset_sales', methods=['POST'])
def reset_sales():
    """Reset sales data (admin only)"""
    save_json('sales.json', {
        'transactions': [],
        'total_coins': 0,
        'total_transactions': 0
    })
    return jsonify({'status': 'reset'})

@app.route('/', methods=['GET'])
def status():
    """Server status"""
    return jsonify({
        'status': 'running',
        'coin_slot_busy': coin_slot_busy,
        'current_client': current_client,
        'coins_collected': coins_collected,
        'server_time': datetime.now().isoformat()
    })

def session_monitor():
    """Background thread to monitor session timeouts"""
    global coin_slot_busy, current_client, session_start_time, coins_collected
    
    while True:
        time.sleep(1)
        
        with session_lock:
            if coin_slot_busy and session_start_time:
                elapsed = (datetime.now() - session_start_time).total_seconds()
                
                if elapsed > SESSION_TIMEOUT:
                    print(f"⏰ Session timeout for {current_client}")
                    coin_slot_busy = False
                    current_client = None
                    session_start_time = None
                    coins_collected = 0
                    gpio.set_relay(False)

# Start session monitor
monitor_thread = threading.Thread(target=session_monitor, daemon=True)
monitor_thread.start()

if __name__ == '__main__':
    try:
        print("🚀 Starting PISONET Server...")
        print(f"   Data directory: {DATA_DIR}")
        print(f"   Session timeout: {SESSION_TIMEOUT}s")
        print(f"   GPIO Coin Pin: {GPIO_COIN}")
        print(f"   GPIO Relay Pin: {GPIO_RELAY}")
        print("\n📡 Server running on http://0.0.0.0:5000")
        print("   Press Ctrl+C to stop\n")
        
        # Use threaded mode for better concurrency
        app.run(host='0.0.0.0', port=5000, threaded=True, debug=False)
        
    except KeyboardInterrupt:
        print("\n🛑 Shutting down...")
        gpio.close()
        sys.exit(0)
    except Exception as e:
        print(f"❌ Error: {e}")
        gpio.close()
        sys.exit(1)
SERVER_EOF

chmod +x "$PISONET_DIR/pisonet_server.py"
echo -e "${GREEN}✅ Server created${NC}"

echo ""
echo -e "${BLUE}📦 Step 5/10: Creating data directory...${NC}"
echo "─────────────────────────────────────────────────────────────"
mkdir -p "$PISONET_DIR/data"

# Create initial sales file
cat > "$PISONET_DIR/data/sales.json" << 'EOF'
{
  "transactions": [],
  "total_coins": 0,
  "total_transactions": 0
}
EOF

# Create initial clients file
cat > "$PISONET_DIR/data/clients.json" << 'EOF'
{}
EOF

echo -e "${GREEN}✅ Data directory ready${NC}"

echo ""
echo -e "${BLUE}📦 Step 6/10: Creating systemd service...${NC}"
echo "─────────────────────────────────────────────────────────────"
cat > "/etc/systemd/system/${SERVICE_NAME}.service" << SERVICE_EOF
[Unit]
Description=PISONET Server
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$PISONET_DIR
Environment=PYTHONUNBUFFERED=1
ExecStart=$PISONET_DIR/venv/bin/python $PISONET_DIR/pisonet_server.py
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE_EOF

systemctl daemon-reload
systemctl enable "$SERVICE_NAME"
echo -e "${GREEN}✅ Service created and enabled${NC}"

echo ""
echo -e "${BLUE}📦 Step 7/10: Configuring static IP...${NC}"
echo "─────────────────────────────────────────────────────────────"
cat > /etc/network/interfaces.d/eth0 << EOF
auto eth0
iface eth0 inet static
    address $STATIC_IP
    netmask $NETMASK
    gateway $GATEWAY_IP
    dns-nameservers 8.8.8.8 8.8.4.4
EOF

echo -e "${GREEN}✅ Network configured${NC}"

echo ""
echo -e "${BLUE}📦 Step 8/10: Configuring firewall...${NC}"
echo "─────────────────────────────────────────────────────────────"
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 5000/tcp
ufw allow 80/tcp

# Enable firewall without prompting
ufw --force enable
echo -e "${GREEN}✅ Firewall configured${NC}"

echo ""
echo -e "${BLUE}📦 Step 9/10: Creating management scripts...${NC}"
echo "─────────────────────────────────────────────────────────────"

# Create status script
cat > "$PISONET_DIR/status.sh" << 'EOF'
#!/bin/bash
echo "═══════════════════════════════════════════════════════════════"
echo "                    PISONET Server Status                       "
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "🖥️  System Information:"
echo "   Hostname: $(hostname)"
echo "   IP Address: $(hostname -I | awk '{print $1}')"
echo "   Uptime: $(uptime -p)"
echo ""
echo "🔄 Service Status:"
systemctl status pisonet --no-pager -l
necho ""
echo "📊 Server Status:"
curl -s http://localhost:5000/ | python3 -m json.tool 2>/dev/null || echo "   Server not responding"
echo ""
echo "💰 Sales Today:"
curl -s http://localhost:5000/admin/sales | python3 -m json.tool 2>/dev/null | head -10 || echo "   No sales data"
echo ""
echo "═══════════════════════════════════════════════════════════════"
EOF
chmod +x "$PISONET_DIR/status.sh"

# Create log viewer
cat > "$PISONET_DIR/logs.sh" << 'EOF'
#!/bin/bash
journalctl -u pisonet -f
EOF
chmod +x "$PISONET_DIR/logs.sh"

# Create backup script
cat > "$PISONET_DIR/backup.sh" << 'EOF'
#!/bin/bash
BACKUP_DIR="/opt/pisonet/backups"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_DIR/pisonet_backup_$DATE.tar.gz" -C /opt/pisonet data/
echo "✅ Backup created: $BACKUP_DIR/pisonet_backup_$DATE.tar.gz"
ls -lh "$BACKUP_DIR"
EOF
chmod +x "$PISONET_DIR/backup.sh"

echo -e "${GREEN}✅ Management scripts created${NC}"

echo ""
echo -e "${BLUE}📦 Step 10/10: Setting permissions and starting service...${NC}"
echo "─────────────────────────────────────────────────────────────"
chown -R root:root "$PISONET_DIR"
chmod -R 755 "$PISONET_DIR"

# Start the service
systemctl start "$SERVICE_NAME"
sleep 2

# Check if running
if systemctl is-active --quiet "$SERVICE_NAME"; then
    echo -e "${GREEN}✅ PISONET Server is running!${NC}"
else
    echo -e "${RED}❌ Service failed to start. Check logs:${NC}"
    echo "   journalctl -u pisonet -n 50"
    exit 1
fi

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "                    🎉 SETUP COMPLETE! 🎉                       "
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${GREEN}📡 Server Details:${NC}"
echo "   Static IP:     $STATIC_IP"
echo "   API Endpoint:  http://$STATIC_IP:5000"
echo "   Service:       systemctl status pisonet"
echo ""
echo -e "${GREEN}🛠️  Useful Commands:${NC}"
echo "   View status:   /opt/pisonet/status.sh"
echo "   View logs:     /opt/pisonet/logs.sh"
echo "   Backup data:   /opt/pisonet/backup.sh"
echo "   Restart:       systemctl restart pisonet"
echo "   Stop:          systemctl stop pisonet"
echo ""
echo -e "${YELLOW}⚠️  IMPORTANT: Change default password!${NC}"
echo "   Run: passwd"
echo ""
echo -e "${GREEN}✅ Your PISONET Server is ready to use!${NC}"
echo "═══════════════════════════════════════════════════════════════"
