# ⚡ PISONET Server - Quick Flash Guide

## 🎯 Goal
Get your Orange Pi running PISONET server in **10 minutes**.

## 📦 Option 1: Use Pre-Built Image (Easiest)

### What You Need
- Orange Pi One (1GB)
- 16GB microSD card (Class 10)
- SD card reader
- Ethernet cable
- 5V/2A power supply

### Step 1: Download Image
```
Download: pisonet-server-v1.0.img.xz
Size: ~2-3 GB compressed
```

### Step 2: Flash SD Card

#### Windows - BalenaEtcher (Recommended)

1. **Download Etcher**
   - Go to: https://www.balena.io/etcher/
   - Download "Etcher for Windows"
   - Install

2. **Flash**
   - Insert SD card
   - Open BalenaEtcher
   - Click "Flash from file"
   - Select `pisonet-server-v1.0.img.xz`
   - Click "Select target"
   - Choose your SD card
   - Click "Flash!"
   - Wait 10-20 minutes
   - Done!

#### Windows - Win32DiskImager

1. **Download** from: https://sourceforge.net/projects/win32diskimager/

2. **Extract image**
   - Right-click `pisonet-server-v1.0.img.xz`
   - Open with 7-Zip or WinRAR
   - Extract to get `.img` file (~4-6 GB)

3. **Flash**
   - Open Win32DiskImager
   - Select extracted `.img` file
   - Select SD card drive
   - Click Write
   - Wait 10-20 minutes

#### Mac/Linux

```bash
# Using dd (terminal)
# Uncompress first
xz -d pisonet-server-v1.0.img.xz

# Find SD card (usually /dev/sdb or /dev/mmcblk0)
lsblk

# Flash (replace X with your device)
sudo dd if=pisonet-server-v1.0.img of=/dev/sdX bs=4M status=progress
sync
```

### Step 3: First Boot

1. **Insert SD** into Orange Pi
2. **Connect Ethernet** to router
3. **Connect power**
4. **Wait 2-3 minutes** for first boot

### Step 4: Find Orange Pi IP

#### Method 1: Router Admin
- Login to router (usually 192.168.1.1)
- Look for device "pisonet-server"
- Note the IP

#### Method 2: IP Scanner
- Download "Advanced IP Scanner"
- Scan network
- Look for "pisonet-server"

#### Method 3: Default IP
- Try connecting to: `192.168.1.100`

### Step 5: Test Connection

```bash
# From any PC on same network
ssh root@192.168.1.100
# Password: pisonet123

# Check server status
/opt/pisonet/status.sh

# Check API
curl http://192.168.1.100:5000
```

### Step 6: Change Password ⚠️

```bash
ssh root@192.168.1.100
passwd
# Enter new password twice
```

---

## 🔧 Option 2: Automated Script (If No Image)

If you don't have the `.img` file, use the automated setup:

### Step 1: Flash Standard Armbian

1. **Download Armbian**
   ```
   https://www.armbian.com/orange-pi-one/
   ```

2. **Flash to SD** using same tools as above

3. **Boot Orange Pi**
   - Complete initial setup (root password, user)
   - Connect to network

### Step 2: Run Setup Script

```bash
# SSH into Orange Pi
ssh root@<orange_pi_ip>

# Download and run setup
curl -fsSL https://your-server.com/orange_pi_autosetup.sh | bash

# Follow prompts
# Total time: ~10 minutes
```

### Step 3: Done!

Server is running at `http://<orange_pi_ip>:5000`

---

## 🌐 Client Configuration

In your PISONET client app, update the server URL:

```javascript
// Edit src/hooks/useServerAPI.ts
const SERVER_URL = 'http://192.168.1.100:5000';
```

Then rebuild and deploy to client PCs.

---

## 🚨 Troubleshooting

### Cannot SSH
- Check network connection
- Verify IP address
- Try: `ping 192.168.1.100`

### Service Not Running
```bash
ssh root@192.168.1.100
systemctl status pisonet
journalctl -u pisonet -n 50
```

### Wrong IP Address
```bash
# Check current IP
ip addr show eth0

# Edit network config
nano /etc/network/interfaces.d/eth0

# Restart networking
systemctl restart networking
```

### Cannot Access API
```bash
# Check firewall
ufw status

# Check if server listening
netstat -tlnp | grep 5000
```

---

## ✅ Verification Checklist

After flashing and first boot:

- [ ] Orange Pi boots successfully
- [ ] Can SSH with root/pisonet123
- [ ] Can ping from client PC
- [ ] API responds: `curl http://192.168.1.100:5000`
- [ ] Changed default password
- [ ] Client app can connect to server
- [ ] Coin slot relay activates on insert

---

## 📞 Support

If stuck:
1. Check `INSTALLATION_GUIDE.md`
2. Review `TROUBLESHOOTING.md`
3. Check logs: `/opt/pisonet/logs.sh`

---

## 🎉 You're Ready!

Your PISONET server should now be running. Deploy client apps to PCs and start earning! 💰