# 📦 PISONET System Installation Guide

## System Requirements

### Orange Pi (Server)
- Orange Pi One (1GB) or similar
- Micro SD Card (8GB+)
- Ethernet cable
- Power supply (5V/2A)
- Relay module
- 12V Coin Slot
- Jumper wires

### Windows PCs (Clients)
- Windows 10/11
- 4GB RAM minimum
- Ethernet connection
- 1080p display

---

## 🔧 PART 1: Orange Pi Server Setup

### Step 1: Prepare Orange Pi

1. **Download Armbian**
   ```bash
   # Download Armbian for Orange Pi One
   https://www.armbian.com/orange-pi-one/
   ```

2. **Flash to SD Card**
   - Use BalenaEtcher or Win32DiskImager
   - Flash the Armbian image to your SD card

3. **First Boot**
   - Insert SD card into Orange Pi
   - Connect ethernet cable
   - Power on
   - Wait 2-3 minutes for first boot
   - Find IP address from router or use monitor

### Step 2: Initial Configuration

```bash
# SSH into Orange Pi (default credentials: root/1234)
ssh root@<orange_pi_ip>

# Change password when prompted
# Create regular user

# Update system
apt update && apt upgrade -y

# Install required packages
apt install -y python3-pip python3-venv git vim

# Install GPIO support
apt install -y python3-libgpiod python3-periphery

# Enable SPI/I2C if needed
armbian-config
```

### Step 3: Install PISONET Server

```bash
# Create app directory
mkdir -p /opt/pisonet
cd /opt/pisonet

# Create Python virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install flask flask-cors gunicorn

# Create the server files
# (Copy the contents of server.py from the project)
nano server.py

# Create data directory
mkdir -p data

# Create systemd service
sudo nano /etc/systemd/system/pisonet.service
```

Paste this into the service file:
```ini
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

[Install]
WantedBy=multi-user.target
```

```bash
# Enable and start service
sudo systemctl enable pisonet
sudo systemctl start pisonet

# Check status
sudo systemctl status pisonet

# View logs
sudo journalctl -u pisonet -f
```

### Step 4: Hardware Wiring

```
Orange Pi GPIO (26-pin header):
┌─────────────────────────────────────┐
│  3.3V  (1) │  5V     (2)           │
│  GPIO  (3) │  5V     (4)           │
│  GPIO  (5) │  Ground (6) ──────────┼──► Relay GND
│  GPIO  (7) │  GPIO   (8)           │
│  Ground  (9)│ GPIO   (10)          │
│  GPIO (11) │ GPIO   (12) ────► 270Ω ──► LED+ (Coin Slot)
│  GPIO (13) │ Ground (14) ──────────┼──► Coin Slot GND
│  GPIO (15) │ GPIO   (16) ◄─────────┼──► Coin Signal
│     ...                              │
└─────────────────────────────────────┘

Wiring Diagram:
═══════════════════════════════════════

    Orange Pi                    Coin Slot
    ┌─────────┐                  ┌──────────┐
    │ GPIO 12 ├─────270Ω──────► │ LED+     │
    │         │                  │          │
    │ Ground  ├────────────────► │ GND      │
    │         │                  │          │
    │ GPIO 16 │◄────────────────┤ Signal   │
    └─────────┘                  └──────────┘
    
    
    Orange Pi                    Relay Module
    ┌─────────┐                  ┌──────────┐
    │ GPIO 6  ├────────────────► │ GND      │
    │         │                  │          │
    │ GPIO 7  ├────────────────► │ IN1      │
    │         │                  │          │
    │ 5V (4)  ├────────────────► │ VCC      │
    └─────────┘                  └──────────┘
                                   │
                                   ▼
                              Coin Slot 12V

Important:
- Coin slot signal is LOW (active) when coin inserted
- Relay connects 12V to coin slot when activated
- Use pull-up resistor for coin signal (or enable internal pull-up)
```

### Step 5: Configure Static IP

```bash
# Edit network configuration
sudo nano /etc/network/interfaces
```

Add:
```
auto eth0
iface eth0 inet static
    address 192.168.1.100
    netmask 255.255.255.0
    gateway 192.168.1.1
    dns-nameservers 8.8.8.8
```

```bash
# Restart networking
sudo systemctl restart networking
```

---

## 💻 PART 2: Windows Client Setup

### Method 1: Direct Web Browser (Simplest)

1. **Copy the built files**
   ```
   Copy the entire 'dist' folder to each Windows PC
   ```

2. **Modify the API URL**
   ```javascript
   // In src/hooks/useServerConnection.ts, change:
   const SERVER_URL = 'http://192.168.1.100:5000';
   // To your Orange Pi's IP
   ```

3. **Rebuild the project**
   ```bash
   npm run build
   ```

4. **Run the app**
   - Double-click `dist/index.html`
   - Or use a local server

### Method 2: Native App with PyQt (Recommended)

1. **Install Python on Windows**
   ```
   https://www.python.org/downloads/
   ```

2. **Install dependencies**
   ```bash
   pip install PyQt5 pywin32 keyboard requests
   ```

3. **Create the client app**
   Save this as `pisonet_client.py`:
   ```python
   #!/usr/bin/env python3
   import sys
   import os
   from PyQt5.QtWidgets import *
   from PyQt5.QtCore import *
   from PyQt5.QtWebEngineWidgets import *
   import winreg
   import keyboard
   
   class PisonetClient(QMainWindow):
       def __init__(self):
           super().__init__()
           self.setWindowTitle("PISONET Client")
           self.showFullScreen()
           self.setWindowFlags(
               Qt.FramelessWindowHint |
               Qt.WindowStaysOnTopHint |
               Qt.Tool
           )
           
           # Web view
           self.browser = QWebEngineView()
           self.browser.setUrl(QUrl("http://192.168.1.100/pisonet"))
           self.setCentralWidget(self.browser)
           
           # Block keys
           keyboard.block_key('alt')
           keyboard.block_key('f4')
           keyboard.block_key('windows')
           keyboard.block_key('tab')
           keyboard.block_key('ctrl')
           
           # Disable Task Manager
           self.disable_task_manager()
           
       def disable_task_manager(self):
           try:
               key = winreg.CreateKey(winreg.HKEY_CURRENT_USER, 
                   r"Software\Microsoft\Windows\CurrentVersion\Policies\System")
               winreg.SetValueEx(key, "DisableTaskMgr", 0, winreg.REG_DWORD, 1)
               winreg.CloseKey(key)
           except:
               pass
               
       def closeEvent(self, event):
           # Prevent closing
           event.ignore()
   
   if __name__ == "__main__":
       app = QApplication(sys.argv)
       window = PisonetClient()
       window.show()
       sys.exit(app.exec_())
   ```

4. **Create startup shortcut**
   - Press `Win + R`
   - Type `shell:startup`
   - Create shortcut to your Python script
   - Or convert to .exe with PyInstaller:
   ```bash
   pip install pyinstaller
   pyinstaller --onefile --windowed pisonet_client.py
   ```

### Method 3: Electron App (Most Professional)

1. **Install Node.js**
   ```
   https://nodejs.org/
   ```

2. **Create Electron wrapper**
   ```bash
   npm install electron --save-dev
   ```

3. **Create main.js**
   ```javascript
   const { app, BrowserWindow } = require('electron');
   
   function createWindow() {
     const win = new BrowserWindow({
       fullscreen: true,
       frame: false,
       alwaysOnTop: true,
       kiosk: true,
       webPreferences: {
         nodeIntegration: true
       }
     });
     
     win.loadFile('dist/index.html');
   }
   
   app.whenReady().then(createWindow);
   ```

4. **Build and deploy**
   ```bash
   npx electron-builder
   ```

---

## 🔌 PART 3: Network Configuration

### Router Setup

1. **Connect all devices to same router**
   - Orange Pi via Ethernet
   - All Windows PCs via Ethernet/WiFi

2. **Assign static IPs**
   ```
   Orange Pi: 192.168.1.100
   PC1:       192.168.1.101
   PC2:       192.168.1.102
   PC3:       192.168.1.103
   etc...
   ```

3. **No internet required**
   - System works completely offline
   - Only local LAN communication

### Testing Connection

```bash
# From Windows PC, test Orange Pi connection
ping 192.168.1.100

# Test API
curl http://192.168.1.100:5000/coin_status
```

---

## 🧪 PART 4: Testing the System

### Server Test

```bash
# Check if server is running
curl http://192.168.1.100:5000/coin_status

# Should return:
{"coins": 0, "done": false}

# Test coin session
curl -X POST http://192.168.1.100:5000/start_coin_session \
  -H "Content-Type: application/json" \
  -d '{"client_id": "PC1"}'
```

### Hardware Test

```bash
# Manual relay test (on Orange Pi)
python3 -c "
from periphery import GPIO
import time
relay = GPIO('/dev/gpiochip0', 7, 'out')
relay.write(True)  # Turn on
print('Relay ON - Coin slot should have power')
time.sleep(3)
relay.write(False) # Turn off
print('Relay OFF')
"
```

### Client Test

1. Open the client app
2. You should see the LOCKED screen
3. Click "Insert Money"
4. Insert coin in slot
5. Should detect and start session

---

## 🚨 Troubleshooting

### Server Issues

```bash
# Server not starting
sudo systemctl restart pisonet
sudo journalctl -u pisonet -f

# Permission issues
sudo chown -R root:root /opt/pisonet

# Port already in use
sudo lsof -i :5000
sudo kill -9 <PID>
```

### GPIO Issues

```bash
# Check GPIO permissions
ls -la /dev/gpiochip*

# Fix permissions
sudo chmod 666 /dev/gpiochip0

# Test GPIO manually
python3 -c "from periphery import GPIO; g = GPIO('/dev/gpiochip0', 16, 'in'); print(g.read())"
```

### Client Issues

```bash
# Can't connect to server
# Check firewall
ping 192.168.1.100

# Windows Firewall - allow the app
# Disable Windows Defender SmartScreen if needed

# Task Manager still accessible
# Run client as Administrator
# Apply registry fix manually
```

### Coin Slot Issues

```
- No power: Check 12V supply and relay wiring
- Not detecting: Check signal wire connection
- Wrong pulse: Adjust pulse width setting on coin slot
- Multiple counts: Add debounce in software
```

---

## 📝 Quick Reference

### File Locations

| File | Location |
|------|----------|
| Server | `/opt/pisonet/server.py` |
| Data | `/opt/pisonet/data/` |
| Logs | `sudo journalctl -u pisonet` |
| Config | `/opt/pisonet/data/settings.json` |

### Commands

```bash
# Start/Stop/Restart server
sudo systemctl start pisonet
sudo systemctl stop pisonet
sudo systemctl restart pisonet

# View logs
sudo journalctl -u pisonet -f

# Check GPIO status
cat /sys/kernel/debug/gpio

# Backup data
cp -r /opt/pisonet/data ~/pisonet_backup
```

### Admin Access

- **Hotkey**: F10
- **Default Password**: `123`

---

## ✅ Post-Installation Checklist

- [ ] Orange Pi has static IP
- [ ] Server starts automatically on boot
- [ ] All Windows PCs can ping Orange Pi
- [ ] Clients auto-start on Windows login
- [ ] Task Manager disabled on clients
- [ ] Keyboard shortcuts blocked
- [ ] Coin slot detects coins properly
- [ ] Relay activates/deactivates correctly
- [ ] Multiple client contention works
- [ ] Admin panel accessible (F10)
- [ ] Sales data saving correctly

---

## 📞 Support

If you encounter issues:

1. Check logs: `sudo journalctl -u pisonet -f`
2. Verify GPIO: `python3 -c "from periphery import GPIO; print(GPIO('/dev/gpiochip0', 16, 'in').read())"`
3. Test API manually with curl
4. Check all wiring connections
5. Verify static IP configuration

---

## 🎉 You're Done!

Your PISONET system should now be fully operational!

Next steps:
1. Change the default admin password
2. Customize branding in settings
3. Test with real customers
4. Monitor sales daily
5. Backup data regularly