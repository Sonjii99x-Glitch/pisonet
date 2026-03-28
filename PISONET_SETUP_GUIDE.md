# PISONET Timer & Coin Control System - Complete Setup Guide

## 📋 Table of Contents
1. [System Overview](#system-overview)
2. [Hardware Requirements](#hardware-requirements)
3. [Orange Pi Server Setup](#orange-pi-server-setup)
4. [Windows Client Installation](#windows-client-installation)
5. [Configuration](#configuration)
6. [API Reference](#api-reference)
7. [Troubleshooting](#troubleshooting)

---

## System Overview

PISONET is an offline, centralized timer and coin control system designed for internet cafes and gaming arcades. It consists of:

- **Orange Pi Server**: Central controller managing coin slot, relay, and client sessions
- **Windows Clients**: Display locked screens with timer control
- **LAN Communication**: All devices connected via router/switch
- **No Database**: Uses JSON files for data persistence

### Architecture
```
┌─────────────────┐
│  Orange Pi      │
│  (Flask API)    │
│  GPIO + Relay   │
│  Coin Detection │
└────────┬────────┘
         │
    ┌────┴─────┬──────────┐
    │    LAN   │          │
    │  Router  │          │
    │          │          │
┌───▼──┐  ┌────▼──┐  ┌────▼──┐
│ PC 1 │  │ PC 2  │  │ PC 3  │
│Lock  │  │Lock   │  │Lock   │
│UI    │  │UI     │  │UI     │
└──────┘  └───────┘  └───────┘
```

---

## Hardware Requirements

### Server Side (Orange Pi)
- **Orange Pi One** (1GB RAM recommended)
- **5V Power Supply** for Orange Pi
- **Relay Module** (2-channel, 5V logic with 12V switching)
- **GPIO Cables** (4x for relay and coin detection)
- **12V Power Supply** (for coin slot and relay coil)

### Client Side
- **Windows 10/11 PCs** (any specs)
- **Network Interface** (Ethernet or WiFi)

### Coin Slot
- **12V Coin Slot Validator** (standard arcade type)
- **12V Relay** to control power

---

## Orange Pi Server Setup

### Step 1: Flash Orange Pi OS

1. Download **Armbian** for Orange Pi One from [armbian.com](https://www.armbian.com)
2. Flash to microSD card using **Balena Etcher**
3. Boot Orange Pi and complete initial setup
4. Update system:
```bash
sudo apt update
sudo apt upgrade -y
```

### Step 2: Install Python & Dependencies

```bash
sudo apt install python3 python3-pip python3-dev -y
sudo apt install build-essential libssl-dev libffi-dev -y

# Install Flask and required libraries
pip3 install flask flask-cors python-dotenv

# Optional: Install for GPIO control
pip3 install RPi.GPIO
```

### Step 3: Setup GPIO for Coin Detection and Relay

Connect your hardware:
- **GPIO 17 (Pin 11)**: Relay Control (coin slot power)
- **GPIO 27 (Pin 13)**: Coin Pulse Detection (input)
- **GND**: Connect to ground
- **5V**: Power for logic levels

### Step 4: Create PISONET Server Application

Create `/home/pi/pisonet_server/app.py`:

```python
# See: pisonet_server.py file in this repository
```

### Step 5: Configure Environment

Create `/home/pi/pisonet_server/.env`:

```
FLASK_ENV=production
FLASK_DEBUG=False
PISONET_PORT=5000
PISONET_HOST=0.0.0.0
COIN_SLOT_TIMEOUT=60
RELAY_GPIO_PIN=17
COIN_DETECT_GPIO_PIN=27
COIN_VALUE=15
```

### Step 6: Run Server

```bash
cd /home/pi/pisonet_server
python3 app.py
```

Or set up systemd service for auto-start:

```bash
sudo nano /etc/systemd/system/pisonet.service
```

Add:
```ini
[Unit]
Description=PISONET Timer Server
After=network.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi/pisonet_server
ExecStart=/usr/bin/python3 /home/pi/pisonet_server/app.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable pisonet
sudo systemctl start pisonet
```

### Step 7: Configure Static IP

Edit `/etc/network/interfaces`:
```bash
sudo nano /etc/network/interfaces
```

For Ethernet:
```
auto eth0
iface eth0 inet static
    address 192.168.1.100
    netmask 255.255.255.0
    gateway 192.168.1.1
    dns-nameservers 8.8.8.8 8.8.4.4
```

Restart networking:
```bash
sudo systemctl restart networking
```

---

## Windows Client Installation

### Option 1: Web-Based Client (Browser)

1. Open any browser on Windows PC
2. Navigate to: `http://192.168.1.100:5000`
3. Client will automatically register with Orange Pi

### Option 2: Packaged Executable (Recommended)

The web app can be packaged as an executable using:

```bash
# Build the web app
npm run build

# The dist folder contains HTML/JS that can be served
# For Windows, consider using Electron to wrap it as an app
```

### Option 3: Startup Configuration

Create a shortcut to auto-launch at Windows startup:

1. Create batch file `run_pisonet.bat`:
```batch
@echo off
cd C:\path\to\pisonet
start http://192.168.1.100:5000
```

2. Copy to startup folder:
```
C:\Users\[Username]\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup
```

### Step 1: Configure Client Settings

First time launch:
1. Press **F10** to open Admin Panel
2. Enter password (default: **123**)
3. Go to **Settings** tab
4. Update:
   - System Name
   - Server URL: `http://192.168.1.100:5000`
   - Coin Value (pesos per minute)
   - Branding color
5. Save and restart

### Step 2: Disable Windows Lock & Screensaver (Optional)

For uninterrupted operation:

```powershell
# Run PowerShell as Administrator
powershell -Command "Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Services\Ntkrnlmp' -Name 'DisplayString' -Value 0"
```

Or use Group Policy Editor:
1. Press `Win + R`, type `gpedit.msc`
2. Navigate to: Computer Configuration > Administrative Templates > System > Power Management
3. Disable Sleep/Hibernate

### Step 3: Optional - Disable Task Manager

Add to Windows registry (as Administrator):

```batch
reg add HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System /v DisableTaskMgr /t REG_DWORD /d 1 /f
```

---

## Configuration

### System Settings (via Admin Panel - F10)

**Access**: Press `F10` → Enter password (default: `123`)

**Tabs Available**:

1. **Dashboard**
   - View system status
   - Check current state and time remaining
   - Monitor server connection

2. **Settings**
   - System Name: Display name for the cafe/arcade
   - Coin Value: Price per minute (e.g., ₱15/minute)
   - Server URL: IP address of Orange Pi
   - Brand Color: Customization for UI

3. **Control**
   - Force Unlock: Start a free session
   - Force Stop: End current session
   - Add Time: Add minutes to current session

### Configuration Files

**On Client** (stored in LocalStorage):
```json
{
  "systemName": "PISONET Timer",
  "serverUrl": "http://192.168.1.100:5000",
  "coinValue": 15,
  "adminPassword": "123",
  "branding": {
    "name": "PISONET",
    "color": "#FF6B35"
  },
  "soundEnabled": true
}
```

**On Server** (`/home/pi/pisonet_server/`):
- `sessions.json`: Active client sessions
- `sales.json`: Transaction history
- `settings.json`: Global system settings

---

## API Reference

### Base URL
```
http://[Orange_Pi_IP]:5000/api
```

### Endpoints

#### 1. Start Coin Session
**POST** `/api/start_coin_session`

Request:
```json
{
  "client_id": "PC_ABC123DEF"
}
```

Response (Success):
```json
{
  "status": "started",
  "session_id": "sess_12345",
  "timeout": 60
}
```

Response (Busy):
```json
{
  "status": "busy",
  "message": "Coin slot is currently busy"
}
```

---

#### 2. Get Coin Status
**GET** `/api/coin_status`

Response:
```json
{
  "coins": 2,
  "done": false,
  "session_id": "sess_12345"
}
```

---

#### 3. Stop Coin Session
**POST** `/api/stop_coin_session`

Request:
```json
{
  "client_id": "PC_ABC123DEF"
}
```

Response:
```json
{
  "status": "success",
  "coins": 2,
  "amount": 30,
  "session_id": "sess_12345"
}
```

---

#### 4. Heartbeat
**POST** `/api/heartbeat`

Request:
```json
{
  "client_id": "PC_ABC123DEF"
}
```

Response:
```json
{
  "status": "ok",
  "timestamp": 1234567890
}
```

---

#### 5. Server Status (Optional)
**GET** `/api/status`

Response:
```json
{
  "status": "online",
  "version": "1.0.0",
  "uptime": 3600,
  "active_sessions": 2,
  "total_coins": 150
}
```

---

## Troubleshooting

### Client can't connect to server

**Symptoms**: "System offline or server unreachable"

**Solutions**:
1. Check Orange Pi IP: `ifconfig`
2. Ping from client: `ping 192.168.1.100`
3. Check firewall: `sudo ufw allow 5000`
4. Verify Flask is running: `ps aux | grep python`
5. Check logs: `journalctl -u pisonet -f`

### Coin slot not detecting coins

**Symptoms**: No coins registered even after inserting

**Solutions**:
1. Check GPIO connections (Pin 27)
2. Test GPIO: `gpio readall` or `pinout`
3. Verify coin slot power (12V)
4. Check relay status
5. Review server logs for GPIO errors

### Timer not syncing

**Symptoms**: Timer runs out of sync between server and client

**Solutions**:
1. Ensure good network connection
2. Reduce polling interval in code
3. Manually sync via Admin Panel
4. Check server time: `date`
5. Synchronize system clocks with NTP

### Task Manager opens on client

**Symptoms**: Can exit locked screen via Task Manager

**Solutions**:
1. Disable Task Manager via registry (see Setup)
2. Run app in fullscreen mode
3. Use kiosk mode if available
4. Consider packaging as Electron app with locked window

### Multiple clients accessing coin slot

**Symptoms**: Coins counted twice or lost

**Solutions**:
1. Verify coin_slot_busy lock on server
2. Check session timeout (should be 60s)
3. Monitor active sessions via Admin Panel
4. Review sales.json for discrepancies

---

## Performance Optimization

### For Smooth Operation:

1. **Server**:
   - Run on solid state storage
   - Keep Armbian updated
   - Monitor CPU/RAM usage
   - Set appropriate session timeout

2. **Network**:
   - Use Gigabit Ethernet if possible
   - Isolate PISONET LAN from WAN
   - Keep router near Orange Pi

3. **Clients**:
   - Use modern browsers (Chrome/Edge)
   - Disable unnecessary background apps
   - Keep Windows updated
   - Consider hardwired Ethernet over WiFi

---

## Backup & Recovery

### Backup Sales Data

```bash
# On Orange Pi
cp -r /home/pi/pisonet_server /backup/pisonet_$(date +%Y%m%d)
```

### Restore from Backup

```bash
cp /backup/pisonet_YYYYMMDD/* /home/pi/pisonet_server/
sudo systemctl restart pisonet
```

---

## Security Notes

⚠️ **Important for Production**:

1. Change default admin password immediately
2. Use static IPs for all devices
3. Isolate PISONET network from internet-facing networks
4. Enable SSL/TLS if accessible from WAN (not recommended)
5. Regularly backup sales data
6. Monitor system logs for unauthorized access
7. Keep all software updated

---

## Support & Debugging

### Enable Debug Logging

In `app.py`:
```python
app.config['ENV'] = 'development'
app.config['DEBUG'] = True
```

View logs:
```bash
tail -f /var/log/pisonet.log
```

### System Monitoring

```bash
# Monitor Orange Pi resources
htop

# Check network activity
iftop

# Monitor GPIO
gpio readall
```

---

## Additional Resources

- [Orange Pi Documentation](http://orangepi.org)
- [Armbian Wiki](https://docs.armbian.com)
- [Flask Documentation](https://flask.palletsprojects.com)
- [GPIO Documentation](https://pinout.xyz)

---

**Version**: 1.0.0  
**Last Updated**: 2024  
**License**: MIT
