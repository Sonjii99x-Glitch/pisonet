#!/bin/bash

# PISONET Server Installation Script for Orange Pi
# Run with: bash install_server.sh

set -e

echo "╔════════════════════════════════════════════╗"
echo "║   PISONET Server Installation Script       ║"
echo "║   Orange Pi One Setup                      ║"
echo "╚════════════════════════════════════════════╝"
echo ""

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   echo "⚠️  This script should be run with sudo"
   echo "Usage: sudo bash install_server.sh"
   exit 1
fi

# Step 1: Update system
echo "📦 Step 1: Updating system packages..."
apt-get update
apt-get upgrade -y

# Step 2: Install dependencies
echo "📥 Step 2: Installing Python and dependencies..."
apt-get install -y \
    python3 \
    python3-pip \
    python3-dev \
    build-essential \
    libssl-dev \
    libffi-dev \
    git

# Step 3: Install Python packages
echo "🐍 Step 3: Installing Python packages..."
pip3 install --upgrade pip
pip3 install -r requirements.txt

# Step 4: Create pisonet directory
echo "📁 Step 4: Creating PISONET server directory..."
mkdir -p /home/pi/pisonet_server
mkdir -p /home/pi/pisonet_server/pisonet_data
cd /home/pi/pisonet_server

# Step 5: Copy server files
echo "📄 Step 5: Setting up server files..."
if [ -f "pisonet_server.py" ]; then
    echo "✓ Server file already exists"
else
    # Create server file from current directory
    cp ../pisonet_server.py . 2>/dev/null || {
        echo "⚠️  pisonet_server.py not found in parent directory"
        echo "Please copy pisonet_server.py to /home/pi/pisonet_server/"
    }
fi

# Step 6: Create .env file
echo "⚙️  Step 6: Creating .env configuration..."
cat > .env << EOF
FLASK_ENV=production
FLASK_DEBUG=False
PISONET_PORT=5000
PISONET_HOST=0.0.0.0
COIN_SLOT_TIMEOUT=60
RELAY_GPIO_PIN=17
COIN_DETECT_GPIO_PIN=27
COIN_VALUE=15
EOF

echo "✓ Configuration created in .env"

# Step 7: Create systemd service
echo "🔧 Step 7: Creating systemd service..."
cat > /etc/systemd/system/pisonet.service << 'EOF'
[Unit]
Description=PISONET Timer & Coin Control Server
After=network.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi/pisonet_server
ExecStart=/usr/bin/python3 /home/pi/pisonet_server/pisonet_server.py
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable pisonet
echo "✓ Service file created and enabled"

# Step 8: Set permissions
echo "🔐 Step 8: Setting file permissions..."
chown -R pi:pi /home/pi/pisonet_server
chmod 755 /home/pi/pisonet_server
chmod 755 /home/pi/pisonet_server/pisonet_data
chmod 644 /home/pi/pisonet_server/pisonet_server.py

# Step 9: Optional - Install RPi.GPIO for real hardware
echo ""
read -p "❓ Install RPi.GPIO for hardware GPIO control? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "📦 Installing RPi.GPIO..."
    pip3 install RPi.GPIO
    echo "✓ RPi.GPIO installed"
fi

# Step 10: Test Flask installation
echo ""
echo "✅ Step 10: Verifying Flask installation..."
python3 -c "import flask; import flask_cors; print(f'✓ Flask {flask.__version__} installed')"

# Step 11: Configure firewall (if ufw is installed)
if command -v ufw &> /dev/null; then
    echo ""
    echo "🔒 Step 11: Configuring firewall..."
    ufw allow 5000/tcp
    echo "✓ Port 5000 opened in firewall"
fi

# Summary
echo ""
echo "╔════════════════════════════════════════════╗"
echo "║        Installation Complete! ✓            ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Edit configuration (optional):"
echo "   sudo nano /home/pi/pisonet_server/.env"
echo ""
echo "2. Start the server:"
echo "   sudo systemctl start pisonet"
echo ""
echo "3. Check server status:"
echo "   sudo systemctl status pisonet"
echo ""
echo "4. View server logs:"
echo "   sudo journalctl -u pisonet -f"
echo ""
echo "5. Test the API:"
echo "   curl http://localhost:5000/api/health"
echo ""
echo "6. Access web interface:"
echo "   http://$(hostname -I | awk '{print $1}'):5000"
echo ""
echo "⚙️  Configuration file: /home/pi/pisonet_server/.env"
echo "📊 Data directory: /home/pi/pisonet_server/pisonet_data"
echo "🔌 Server port: 5000"
echo ""
echo "📖 Setup Guide: See PISONET_SETUP_GUIDE.md"
echo "🔌 Wiring Guide: See HARDWARE_WIRING.md"
echo ""

# Optional: Start server now
echo ""
read -p "❓ Start PISONET server now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 Starting server..."
    systemctl start pisonet
    sleep 2
    echo ""
    echo "Server status:"
    systemctl status pisonet --no-pager
    echo ""
    echo "✅ Server is running!"
    echo "Access at: http://$(hostname -I | awk '{print $1}'):5000"
fi
