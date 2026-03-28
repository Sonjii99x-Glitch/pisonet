# 🚀 PISONET Quick Start Guide

## Fastest Installation Method

### Orange Pi Server (5 minutes)

```bash
# 1. SSH into your Orange Pi
ssh root@<orange_pi_ip>

# 2. Download and run installer
curl -fsSL https://raw.githubusercontent.com/yourrepo/pisonet/main/orange_pi_install.sh | bash

# OR manually:
apt update && apt install -y git
git clone https://github.com/yourrepo/pisonet.git
cd pisonet
chmod +x orange_pi_install.sh
./orange_pi_install.sh
```

**Done!** Server is now running.

### Windows Clients (2 minutes each)

```powershell
# 1. Download the web client
curl -o pisonet-client.zip https://github.com/yourrepo/pisonet/releases/download/v1.0/client.zip
Expand-Archive pisonet-client.zip -DestinationPath C:\PISONET

# 2. Edit config (replace with your Orange Pi IP)
notepad C:\PISONET\config.js
# Change: const SERVER_URL = 'http://192.168.1.100:5000';

# 3. Install as startup app
# Copy shortcut to shell:startup
```

**Done!** Client will auto-start on boot.

---

## Configuration

### 1. Set Static IP on Orange Pi

```bash
# Edit network config
sudo nano /etc/network/interfaces

# Add:
auto eth0
iface eth0 inet static
    address 192.168.1.100
    netmask 255.255.255.0
    gateway 192.168.1.1

# Restart
sudo reboot
```

### 2. Update Client Config

```javascript
// In src/hooks/useServerConnection.ts
const SERVER_URL = 'http://192.168.1.100:5000'; // Your Orange Pi IP
```

Then rebuild:
```bash
npm run build
```

### 3. Hardware Wiring

```
Orange Pi       Component
───────────────────────────────
GPIO 7    ───►  Relay IN
GPIO 12   ───►  Coin Slot LED
GPIO 16   ───◄  Coin Slot Signal
Ground    ───►  Relay GND + Coin Slot GND
5V        ───►  Relay VCC
12V PSU   ───►  Relay → Coin Slot Power
```

---

## Usage

### For Customers

1. **Locked Screen**: Wait for "Insert Money" button
2. **Click Insert**: Opens coin slot for 60 seconds
3. **Insert Coins**: Watch counter increase
4. **Start Playing**: Unlocks PC and starts timer
5. **Time's Up**: Screen locks automatically

### For Admin

1. **Access Admin Panel**: Press `F10` on any client
2. **Enter Password**: Default is `123`
3. **Monitor**: View all PCs, sales, control sessions
4. **Customize**: Change branding, rates, settings

---

## Common Commands

### Server Management

```bash
# Start/Stop/Restart
sudo systemctl start pisonet
sudo systemctl stop pisonet
sudo systemctl restart pisonet

# View logs
sudo journalctl -u pisonet -f

# Check status
sudo systemctl status pisonet

# Test API
curl http://192.168.1.100:5000/coin_status
```

### Hardware Testing

```bash
# Test relay
python3 -c "from periphery import GPIO; r = GPIO('/dev/gpiochip0', 7, 'out'); r.write(True); import time; time.sleep(2); r.write(False)"

# Test coin detection
python3 -c "from periphery import GPIO; c = GPIO('/dev/gpiochip0', 16, 'in'); print(c.read())"
```

---

## Troubleshooting

### Server Not Responding

```bash
# Check if running
curl http://192.168.1.100:5000/coin_status

# If no response:
sudo systemctl restart pisonet
sudo journalctl -u pisonet -f  # Check errors
```

### Coin Not Detecting

1. Check wiring (signal wire to GPIO 16)
2. Test coin slot manually (should beep/LED flash)
3. Check permissions: `ls -la /dev/gpiochip0`
4. Run test script: `python3 test_gpio.py`

### Client Can't Connect

1. Verify network: `ping 192.168.1.100`
2. Check firewall on client
3. Verify SERVER_URL in config
4. Try opening in browser first

### Time Not Counting Down

1. Check heartbeat is sending
2. Verify session is active in admin panel
3. Check for JavaScript errors (F12)

---

## Production Checklist

Before going live:

- [ ] Change default admin password (`123`)
- [ ] Set static IP on Orange Pi
- [ ] Configure Windows clients to auto-start
- [ ] Disable Task Manager on all clients
- [ ] Test coin slot with real coins
- [ ] Test multiple clients simultaneously
- [ ] Verify relay controls power correctly
- [ ] Set up daily backup for data files
- [ ] Train staff on admin panel
- [ ] Print user instructions for customers

---

## Next Steps

1. **Customize**: Change logo, colors, rates
2. **Backup**: Set up automated data backup
3. **Monitor**: Check sales daily
4. **Maintain**: Update software monthly
5. **Scale**: Add more PCs as needed

---

## Getting Help

If stuck:

1. Check the full `INSTALLATION_GUIDE.md`
2. Review `API_TESTING_GUIDE.md`
3. Check logs: `sudo journalctl -u pisonet -f`
4. Verify hardware wiring
5. Test API endpoints manually

---

## That's It!

You now have a fully functional PISONET system running on your Orange Pi controlling multiple Windows PCs!