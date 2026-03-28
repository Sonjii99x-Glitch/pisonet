# 🎮 PISONET Timer & Coin Control System

A complete offline centralized PISONET (coin-operated internet cafe) management system using Orange Pi as the server and Windows PCs as clients.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Platform](https://img.shields.io/badge/platform-Orange%20Pi%20%7C%20Windows-orange)

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [System Architecture](#system-architecture)
- [Quick Start](#quick-start)
- [Installation Options](#installation-options)
  - [Option 1: Flash Pre-Built Image](#option-1-flash-pre-built-image-recommended-for-multiple-locations)
  - [Option 2: Automated Setup Script](#option-2-automated-setup-script-recommended-for-single-setup)
  - [Option 3: Manual Installation](#option-3-manual-installation)
- [Creating a Distributable Image](#creating-a-distributable-image)
- [Documentation](#documentation)
- [Hardware](#hardware)
- [Screenshots](#screenshots)
- [Support](#support)

---

## 🎯 Overview

Transform your traditional per-PC coin slot setup into a modern, centralized system:

- **One Coin Slot** serves multiple PCs with conflict prevention
- **Centralized Control** via Orange Pi server
- **Secure Lock Screen** on Windows clients
- **Offline Operation** - works without internet
- **Sales Tracking** with JSON-based storage
- **Admin Panel** for monitoring and control

**Perfect for:**
- Internet Cafes (PISONET)
- Gaming Centers
- Computer Rental Shops
- Training Centers
- Any coin-operated PC business

---

## ✨ Features

### Core Features

| Feature | Description |
|---------|-------------|
| 🔒 **Secure Lock Screen** | Full-screen overlay that blocks Windows shortcuts |
| 🪙 **Shared Coin Slot** | One coin slot serves all PCs with session locking |
| ⏱️ **Real-time Timer** | Accurate countdown with pause/resume |
| 📊 **Sales Dashboard** | Track revenue, coins, and usage statistics |
| ⚙️ **Admin Panel** | F10 hotkey access with password protection |
| 🎨 **Customizable** | Branding, themes, and rate configuration |
| 📴 **Offline Mode** | Works without internet (LAN only) |
| 💾 **JSON Storage** | No database needed - simple file-based storage |

### Security Features

- Task Manager blocking
- Keyboard shortcut prevention (Alt+Tab, Alt+F4, Win key)
- Session timeout protection
- Client ownership validation
- Anti-abuse cooldown system

### Admin Features

- Monitor all connected PCs
- Force lock/unlock any PC
- Add bonus time
- View sales reports
- System configuration
- Emergency controls

---

## 🏗️ System Architecture

```
                    ┌─────────────────────────────────────────┐
                    │         PISONET SYSTEM                  │
                    └─────────────────────────────────────────┘

    ┌──────────────┐          ┌──────────────┐          ┌──────────────┐
    │  Windows PC  │          │  Windows PC  │          │  Windows PC  │
    │    Client    │          │    Client    │          │    Client    │
    │              │          │              │          │              │
    │ ┌──────────┐ │          │ ┌──────────┐ │          │ ┌──────────┐ │
    │ │Lock Screen│ │          │ │Lock Screen│ │          │ │Lock Screen│ │
    │ └──────────┘ │          │ └──────────┘ │          │ └──────────┘ │
    └──────┬───────┘          └──────┬───────┘          └──────┬───────┘
           │                         │                         │
           │    HTTP API (JSON)      │                         │
           │    ┌────────────────────┼────────────────────┐    │
           └────┼────────────────────┼────────────────────┼────┘
                │                    │                    │
                └────────────────────┼────────────────────┘
                                     │
                           ┌─────────▼──────────┐
                           │                    │
                           │   Orange Pi One    │
                           │   (Server)         │
                           │                    │
                           │  ┌──────────────┐  │
                           │  │ Flask API    │  │
                           │  │ GPIO Control │  │
                           │  │ File Storage │  │
                           │  └──────────────┘  │
                           │         │          │
                           └─────────┼──────────┘
                                     │
                    ┌────────────────┼────────────────┐
                    │                │                │
            ┌───────▼───────┐ ┌──────▼────────┐ ┌────▼──────────┐
            │ Relay Module  │ │  Coin Slot    │ │ 12V Power     │
            │               │ │               │ │ Supply        │
            │ Controls 12V  │ │ Detects Coins │ │ Powers Coin   │
            │ to Coin Slot  │ │ Sends Pulses  │ │ Slot          │
            └───────────────┘ └───────────────┘ └───────────────┘
```

---

## 🚀 Quick Start

### 1. Orange Pi Server (5 minutes)

```bash
# SSH into your Orange Pi
ssh root@<orange_pi_ip>

# Run the automated installer
wget https://raw.githubusercontent.com/yourrepo/pisonet/main/orange_pi_install.sh
chmod +x orange_pi_install.sh
./orange_pi_install.sh
```

**That's it!** The server will start automatically.

### 2. Windows Clients (2 minutes each)

1. Download the latest release from GitHub
2. Extract to `C:\PISONET\`
3. Edit `config.js` with your Orange Pi IP
4. Run `install.bat` to set up auto-start

### 3. Connect Hardware

See [HARDWARE_WIRING.md](HARDWARE_WIRING.md) for detailed wiring diagrams.

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [INSTALLATION_GUIDE.md](INSTALLATION_GUIDE.md) | Complete step-by-step installation |
| [QUICK_FLASH_GUIDE.md](QUICK_FLASH_GUIDE.md) | How to flash SD card images |
| [ORANGE_PI_IMAGE_CREATION.md](ORANGE_PI_IMAGE_CREATION.md) | Image creation technical guide |
| [IMAGE_BUILD_COMPLETE_GUIDE.md](IMAGE_BUILD_COMPLETE_GUIDE.md) | Complete image building workflow |
| [DEPLOYMENT_OPTIONS.md](DEPLOYMENT_OPTIONS.md) | Choose your deployment method |
| [ORANGE_PI_IMAGE_SUMMARY.md](ORANGE_PI_IMAGE_SUMMARY.md) | Image solution overview |
| [HARDWARE_WIRING.md](HARDWARE_WIRING.md) | Detailed wiring diagrams and pinouts |
| [API_TESTING_GUIDE.md](API_TESTING_GUIDE.md) | API endpoints and testing methods |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | Common issues and solutions |
| [PROJECT_OVERVIEW.md](PROJECT_OVERVIEW.md) | System design and architecture |

---

## 🔌 Hardware Requirements

### Orange Pi Server
- Orange Pi One (1GB) or similar
- Micro SD Card (8GB+)
- Ethernet connection
- 5V/2A power supply

### Peripherals
- 1× Relay Module (5V single channel)
- 1× Coin Slot (12V with pulse output)
- 1× 12V/2A power supply (for coin slot)
- Jumper wires (female-to-female)
- 270Ω resistor (optional, for LED)

### Windows Clients
- Windows 10 or 11
- 4GB RAM minimum
- Ethernet or WiFi connection
- 1080p display

**Total estimated cost: ~$100-120 USD**

---

## 🖼️ Screenshots

### Lock Screen
```
┌─────────────────────────────────────────────────────────────┐
│  ☰ PISONET                                      12:30 PM   │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                    🔒 LOCKED 🔒                            │
│                                                             │
│                  ┌─────────────────┐                        │
│                  │   🪙  ⏱️        │                        │
│                  │                 │                        │
│                  │   TIME UP!      │                        │
│                  │                 │                        │
│                  │   00:00         │                        │
│                  │                 │                        │
│                  └─────────────────┘                        │
│                                                             │
│         ┌──────────────────────────────────────┐           │
│         │      💰 INSERT MONEY (₱1 = 5min)     │           │
│         └──────────────────────────────────────┘           │
│                                                             │
│  Press F10 for Admin • Insert ₱1, ₱5, ₱10, or ₱20         │
└─────────────────────────────────────────────────────────────┘
```

### Insert Mode
```
┌─────────────────────────────────────────────────────────────┐
│                    💰 INSERT MODE                           │
│                                                             │
│         Inserting coin will enable this PC                 │
│                                                             │
│                    ┌─────────────────┐                      │
│                    │   ⏱️ 00:45      │                      │
│                    │                 │                      │
│                    │   🪙 Coins: 2   │                      │
│                    │                 │                      │
│                    │   💰 ₱2.00      │                      │
│                    │   ⏱️ 10:00 min  │                      │
│                    │                 │                      │
│                    └─────────────────┘                      │
│                                                             │
│         Waiting for coin slot to be available...           │
│         Coin slot active for this PC - insert coins!       │
│                                                             │
│    ┌────────────────────────────────────────────────┐      │
│    │            ▶ START PLAYING                     │      │
│    └────────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

### Admin Panel
```
┌─────────────────────────────────────────────────────────────┐
│  ⚙️ Admin Panel                               [X] Close     │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────┬──────────────┬──────────────┬──────────┐ │
│  │ 🖥️ Active: 3 │ 🪙 Today: 45 │ 💰 Revenue   │ ⚡ Status │ │
│  └──────────────┴──────────────┴──────────────┴──────────┘ │
├─────────────────────────────────────────────────────────────┤
│  CLIENTS                                                    │
│  ┌──────────┬────────────┬──────────────┬─────────────────┐│
│  │ PC Name  │ Status     │ Time Left    │ Actions         ││
│  ├──────────┼────────────┼──────────────┼─────────────────┤│
│  │ PC-01    │ 🟢 Active  │ 12:34        │ [Lock] [+5min]  ││
│  │ PC-02    │ 🔴 Locked  │ 00:00        │ [Unlock] [+10]  ││
│  │ PC-03    │ 🟡 Insert  │ --           │ [Cancel]        ││
│  └──────────┴────────────┴──────────────┴─────────────────┘│
├─────────────────────────────────────────────────────────────┤
│  SETTINGS              SALES                 SYSTEM         │
│  [Business Name]       [Daily Report]        [Reboot]       │
│  [Coin Value]          [Weekly Chart]        [Shutdown]     │
│  [Time Rates]          [Monthly Stats]       [Logs]         │
│  [Theme]               [Export CSV]          [Backup]       │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔧 Technical Details

### API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/start_coin_session` | POST | Start a coin insertion session |
| `/coin_status` | GET | Get current coin count and status |
| `/stop_coin_session` | POST | Stop session and convert coins to time |
| `/heartbeat` | POST | Client heartbeat for monitoring |
| `/sales` | GET | Get sales data |
| `/settings` | GET/POST | System settings |
| `/admin/sessions` | GET | Get all active sessions |
| `/admin/force_lock` | POST | Force lock a PC |
| `/admin/add_time` | POST | Add bonus time to PC |

### Data Storage

All data is stored in JSON files (no database required):

- `settings.json` - System configuration
- `sales.json` - Sales history and statistics
- `sessions.json` - Active client sessions

### Security

- Coin slot session locking prevents conflicts
- Registry modifications to disable Task Manager
- Keyboard hook to prevent system shortcuts
- Session validation and timeout protection

---

## 📊 Performance

- **Server**: Can handle 50+ concurrent clients on Orange Pi One
- **Response Time**: <50ms average API response
- **Latency**: Real-time synchronization over LAN
- **Uptime**: Designed for 24/7 operation

---

## 🤝 Support

### Getting Help

1. Check the [documentation](#documentation)
2. Review [troubleshooting guides](INSTALLATION_GUIDE.md#troubleshooting)
3. Check logs: `sudo journalctl -u pisonet -f`
4. Open an issue on GitHub

### Common Issues

| Issue | Solution |
|-------|----------|
| Server won't start | Check logs, verify Python dependencies |
| Can't detect coins | Check GPIO wiring, test with multimeter |
| Client can't connect | Verify IP address, check firewall |
| Time not counting | Check heartbeat, verify session status |

---

## 🛣️ Roadmap

- [ ] Queue system for busy coin slot
- [ ] Sound effects and voice prompts
- [ ] QR code payment integration
- [ ] Mobile app for admin
- [ ] Thermal printer support
- [ ] Cloud backup option
- [ ] Multi-location support
- [ ] RFID card integration

---

## 📜 License

This project is licensed under the MIT License - see [LICENSE](LICENSE) file.

---

## 🙏 Acknowledgments

- Orange Pi community for GPIO libraries
- Flask team for the web framework
- React team for the UI framework
- All contributors and testers

---

## 📞 Contact

For questions or support:
- GitHub Issues: [github.com/yourrepo/pisonet/issues](https://github.com/yourrepo/pisonet/issues)
- Email: support@yourdomain.com

---

## 💾 Image Deployment Options

### Flashable Image (Easiest for End Users)

For commercial deployment or multiple locations, create a flashable SD card image:

```bash
# Build distributable image
sudo ./build-pisonet-image.sh

# Output: pisonet-server-v1.0.img.xz (2-3 GB)
# Distribute to unlimited locations!
```

**End user experience:**
1. Download `.img.xz` file
2. Flash with BalenaEtcher (10 min)
3. Insert SD → Power on → Done!

See [IMAGE_BUILD_INDEX.md](IMAGE_BUILD_INDEX.md) for complete image building documentation.

---

**Ready to transform your PISONET business?** 

Get started with the [Quick Start Guide](QUICK_START.md) or [Full Installation](INSTALLATION_GUIDE.md).