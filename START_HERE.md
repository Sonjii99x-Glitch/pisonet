# 🚀 START HERE - PISONET Setup Guide

## Welcome! 

You now have a **complete PISONET system** ready to deploy. This guide will get you running in 30 minutes.

---

## 📋 What You Have

### ✅ Client Application (Web)
- **Location**: `dist/index.html` (246 KB, ready to deploy)
- **Status**: Built and ready
- **Deploy to**: Windows PCs

### ✅ Server Application (Orange Pi)
- **Location**: `pisonet_server.py` & `orange_pi_install.sh`
- **Status**: Ready to install
- **Deploy to**: Orange Pi One

### ✅ Documentation (8 Guides)
1. `README.md` - Overview
2. `INSTALLATION_GUIDE.md` - Complete setup
3. `QUICK_START.md` - Fast setup
4. `HARDWARE_WIRING.md` - Wiring diagrams
5. `API_TESTING.md` - API reference
6. `PISONET_SETUP_GUIDE.md` - Server config
7. `FILE_INDEX.md` - File reference
8. `PROJECT_SUMMARY.md` - Project details

---

## 🎯 3-Step Quick Start

### Step 1: Set Up Orange Pi (10 minutes)

```bash
# 1. SSH into your Orange Pi
ssh root@<orange_pi_ip>

# 2. Download this project
curl -o install.sh https://raw.githubusercontent.com/yourrepo/pisonet/main/orange_pi_install.sh

# 3. Run installer
chmod +x install.sh
./install.sh

# Done! Server is running.
```

### Step 2: Connect Hardware (15 minutes)

```
Orange Pi GPIO Wiring:
======================

GPIO 7  ───► Relay IN1 (orange wire)
GPIO 6  ───► Relay GND (black wire)
5V      ───► Relay VCC (red wire)

GPIO 16 ◄─── Coin Slot SIGNAL (yellow wire)
GPIO 6  ───► Coin Slot GND (black wire)
GPIO 12 ───► Coin Slot LED+ (green wire, via 270Ω resistor)

12V PSU (+) ──► Relay COM
12V PSU (-) ──► Coin Slot GND (shared)
Relay NO    ──► Coin Slot 12V+

Full diagram: See HARDWARE_WIRING.md
```

### Step 3: Deploy to Windows PCs (5 minutes each)

```powershell
# On each Windows PC:

# 1. Create folder
mkdir C:\PISONET

# 2. Copy dist/index.html
# Copy from your USB drive or download

# 3. Create shortcut to startup
# Win+R → shell:startup → Paste shortcut

# 4. (Optional) Create fullscreen launcher
# See INSTALLATION_GUIDE.md for PyQt/Electron options
```

---

## ⚡ Quick Configuration

### 1. Set Orange Pi Static IP

```bash
# On Orange Pi:
sudo nano /etc/network/interfaces

# Add:
auto eth0
iface eth0 inet static
    address 192.168.1.100
    netmask 255.255.255.0
    gateway 192.168.1.1

sudo reboot
```

### 2. Update Client Server URL

```typescript
// In src/hooks/useServerAPI.ts (line 4)
const API_BASE_URL = 'http://192.168.1.100:5000';
// Change to your Orange Pi's IP
```

Then rebuild:
```bash
npm run build
```

### 3. Change Admin Password

```python
# In pisonet_server.py (line 35)
ADMIN_PASSWORD = "123"  # Change this!
```

---

## 🧪 Test Everything

### Test Server
```bash
# From any PC:
curl http://192.168.1.100:5000/coin_status

# Should return: {"coins": 0, "done": false}
```

### Test Hardware
```bash
# On Orange Pi:
python3 -c "
from periphery import GPIO
import time
relay = GPIO('/dev/gpiochip0', 7, 'out')
relay.write(True)  # Click!
time.sleep(2)
relay.write(False) # Click!
"
```

### Test Client
1. Open `dist/index.html` in Chrome/Edge
2. Press F11 for fullscreen
3. Click "Insert Money"
4. Check admin panel (F10, password: 123)

---

## 📖 Documentation Guide

| I want to... | Read this |
|--------------|-----------|
| Understand the system | `README.md` |
| Install everything | `INSTALLATION_GUIDE.md` |
| Set up fast | `QUICK_START.md` |
| Connect hardware | `HARDWARE_WIRING.md` |
| Test APIs | `API_TESTING.md` |
| Configure server | `PISONET_SETUP_GUIDE.md` |
| Find a specific file | `FILE_INDEX.md` |
| See project summary | `PROJECT_SUMMARY.md` |

---

## 🔧 Common Tasks

### Check Server Status
```bash
sudo systemctl status pisonet
sudo journalctl -u pisonet -f
```

### Restart Server
```bash
sudo systemctl restart pisonet
```

### View Sales Data
```bash
cat /opt/pisonet/data/sales.json
```

### Backup Data
```bash
tar -czf backup_$(date +%Y%m%d).tar.gz /opt/pisonet/data/
```

### Update Settings
```bash
sudo nano /opt/pisonet/data/settings.json
sudo systemctl restart pisonet
```

---

## 🚨 Troubleshooting

### Server Won't Start
```bash
# Check logs
sudo journalctl -u pisonet -f

# Check permissions
ls -la /opt/pisonet/

# Fix permissions
sudo chown -R root:root /opt/pisonet
```

### Can't Detect Coins
```bash
# Test GPIO
cat /sys/kernel/debug/gpio

# Test manually
python3 -c "from periphery import GPIO; c = GPIO('/dev/gpiochip0', 16, 'in'); print(c.read())"

# Check wiring - signal should go LOW when coin inserted
```

### Client Can't Connect
```bash
# Test connection
ping 192.168.1.100

# Test API
curl http://192.168.1.100:5000/coin_status

# Check Windows firewall
# Disable or allow the app
```

### Time Not Counting Down
- Check if heartbeat is sending
- Verify session is active in admin panel
- Check browser console (F12) for errors

---

## 🎓 Learning Path

### Complete Beginner
1. Read `README.md`
2. Follow this `START_HERE.md`
3. Check `QUICK_START.md`
4. Read `HARDWARE_WIRING.md`

### Some Experience
1. `QUICK_START.md`
2. `HARDWARE_WIRING.md`
3. `API_TESTING.md`
4. Customize settings

### Advanced User
1. `PROJECT_SUMMARY.md`
2. Read source code
3. Modify for your needs
4. Scale up

---

## 📦 File Sizes

| File | Size | Purpose |
|------|------|---------|
| `dist/index.html` | 246 KB | Client app (deploy this) |
| `pisonet_server.py` | 15 KB | Server code |
| `orange_pi_install.sh` | 8 KB | Server installer |
| Documentation | ~250 KB | 8 guides |
| **Total** | **~520 KB** | Complete system |

---

## ✅ Pre-Flight Checklist

Before opening to customers:

- [ ] Orange Pi has static IP
- [ ] Server starts automatically
- [ ] Coin slot detects coins
- [ ] Relay clicks on/off
- [ ] All Windows PCs can connect
- [ ] Clients auto-start on boot
- [ ] Admin password changed from "123"
- [ ] Task Manager disabled on clients
- [ ] Tested full workflow on each PC
- [ ] Sales data saving correctly
- [ ] Staff trained on admin panel
- [ ] Emergency contacts available

---

## 🎯 Success Criteria

Your system is working when:

✅ Customer can insert coins and play  
✅ Timer counts down accurately  
✅ Screen locks when time expires  
✅ Admin can monitor all PCs  
✅ Sales data is recorded  
✅ Multiple PCs can share one coin slot  
✅ No overlapping sessions occur  

---

## 🆘 Need Help?

1. **Check logs**: `sudo journalctl -u pisonet -f`
2. **Test API**: `curl http://<ip>:5000/coin_status`
3. **Verify wiring**: Use multimeter
4. **Read docs**: Check appropriate guide above
5. **Community**: GitHub issues

---

## 🎉 You're Ready!

Your PISONET system is complete and ready to deploy. The hard work is done - now just follow the steps above to get everything connected and running.

**Estimated time to full deployment: 30-60 minutes**

Good luck with your business!

---

## Quick Commands Reference

```bash
# Server Management
sudo systemctl start pisonet      # Start
sudo systemctl stop pisonet       # Stop
sudo systemctl restart pisonet    # Restart
sudo systemctl status pisonet     # Status
sudo journalctl -u pisonet -f     # Logs

# Data Management
cat /opt/pisonet/data/sales.json              # View sales
sudo nano /opt/pisonet/data/settings.json     # Edit settings
tar -czf backup.tar.gz /opt/pisonet/data/     # Backup

# GPIO Testing
python3 -c "from periphery import GPIO; r = GPIO('/dev/gpiochip0', 7, 'out'); r.write(True)"   # Relay ON
python3 -c "from periphery import GPIO; c = GPIO('/dev/gpiochip0', 16, 'in'); print(c.read())" # Read coin

# API Testing
curl http://192.168.1.100:5000/coin_status
curl -X POST http://192.168.1.100:5000/start_coin_session -H "Content-Type: application/json" -d '{"client_id":"test"}'
```

---

**Remember**: The default admin password is `123` - **CHANGE THIS IMMEDIATELY** after setup!

🚀 **Happy PISONET Operating!** 🚀