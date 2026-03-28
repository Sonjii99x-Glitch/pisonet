# 📁 PISONET Project File Index

## Complete File Structure

```
pisonet/
│
├── 📦 Client Application (React + Vite + TypeScript)
│   │
│   ├── src/
│   │   ├── App.tsx                    # Main application component
│   │   ├── index.css                  # Global styles
│   │   ├── main.tsx                   # Entry point
│   │   │
│   │   ├── types/
│   │   │   └── index.ts               # TypeScript type definitions
│   │   │
│   │   ├── hooks/
│   │   │   ├── useTimer.ts            # Timer countdown logic
│   │   │   └── useServerConnection.ts # API communication
│   │   │
│   │   ├── components/
│   │   │   ├── LockScreen.tsx         # Locked state UI
│   │   │   ├── InsertMode.tsx         # Coin insertion UI
│   │   │   ├── ActiveSession.tsx      # Active timer UI
│   │   │   ├── AdminPanel.tsx         # Admin dashboard
│   │   │   └── Background.tsx         # Visual effects
│   │   │
│   │   └── data/
│   │       └── mockData.ts            # Sample data
│   │
│   ├── index.html                     # HTML template
│   ├── package.json                   # Dependencies
│   ├── tsconfig.json                  # TypeScript config
│   ├── vite.config.ts                 # Vite config
│   ├── tailwind.config.js             # Tailwind CSS config
│   └── postcss.config.js              # PostCSS config
│
├── 🔧 Server (Orange Pi - Python + Flask)
│   │
│   ├── orange_pi/
│   │   └── server.py                  # Flask API server
│   │
│   └── orange_pi_install.sh           # Automated server installer
│
├── 📚 Documentation
│   │
│   ├── README.md                      # Main project readme
│   ├── INSTALLATION_GUIDE.md          # Complete installation
│   ├── QUICK_START.md                 # Quick setup guide
│   ├── HARDWARE_WIRING.md             # Wiring diagrams
│   ├── API_TESTING_GUIDE.md           # API documentation
│   ├── PROJECT_OVERVIEW.md            # System architecture
│   ├── ORANGE_PI_SETUP.md             # Server configuration
│   ├── FILE_INDEX.md                  # This file
│   └── PROJECT_SUMMARY.md             # Executive summary
│
└── 📄 Configuration
    ├── requirements.txt               # Python dependencies
    └── .env.example                   # Environment variables
```

---

## 📋 Document Purposes

### Core Application Files

| File | Purpose | Lines | Status |
|------|---------|-------|--------|
| `src/App.tsx` | Main React component with state machine | 364 | ✅ Complete |
| `src/hooks/useTimer.ts` | Timer countdown with localStorage sync | 56 | ✅ Complete |
| `src/hooks/useServerConnection.ts` | HTTP API client | 44 | ✅ Complete |
| `src/types/index.ts` | TypeScript interfaces | 70 | ✅ Complete |
| `src/components/*.tsx` | UI components (5 files) | ~350 | ✅ Complete |

### Server Files

| File | Purpose | Lines | Status |
|------|---------|-------|--------|
| `orange_pi/server.py` | Flask API + GPIO control | 286 | ✅ Complete |
| `orange_pi_install.sh` | Automated server setup | 250 | ✅ Complete |
| `requirements.txt` | Python dependencies | 4 | ✅ Complete |

### Documentation Files

| File | Purpose | Lines | Audience |
|------|---------|-------|----------|
| `README.md` | Project overview | 350 | Everyone |
| `INSTALLATION_GUIDE.md` | Step-by-step setup | 350 | Installers |
| `QUICK_START.md` | Fast setup | 200 | Experienced |
| `HARDWARE_WIRING.md` | Wiring diagrams | 450 | Technicians |
| `API_TESTING_GUIDE.md` | API reference | 200 | Developers |
| `PROJECT_OVERVIEW.md` | Architecture | 250 | Architects |
| `ORANGE_PI_SETUP.md` | Server config | 250 | Sysadmins |
| `FILE_INDEX.md` | This index | 150 | Everyone |

---

## 🎯 File Usage Guide

### For First-Time Users

1. **Start Here**: `README.md` - Get the big picture
2. **Quick Setup**: `QUICK_START.md` - Get running fast
3. **Full Install**: `INSTALLATION_GUIDE.md` - Complete setup
4. **Hardware**: `HARDWARE_WIRING.md` - Connect components

### For Technicians

1. **Wiring**: `HARDWARE_WIRING.md` - Pinouts and diagrams
2. **GPIO Test**: Commands in `INSTALLATION_GUIDE.md`
3. **Troubleshooting**: `INSTALLATION_GUIDE.md` section
4. **API Testing**: `API_TESTING_GUIDE.md`

### For Developers

1. **Architecture**: `PROJECT_OVERVIEW.md`
2. **API Docs**: `API_TESTING_GUIDE.md`
3. **Source Code**: `src/*.tsx` and `orange_pi/server.py`
4. **Types**: `src/types/index.ts`

### For Administrators

1. **Deployment**: `INSTALLATION_GUIDE.md`
2. **Server Config**: `ORANGE_PI_SETUP.md`
3. **Monitoring**: Admin panel (F10 on clients)
4. **Backup**: Data files in `/opt/pisonet/data/`

---

## 📦 Distribution Package

### What to Deploy

**Orange Pi Server:**
```
/opt/pisonet/
├── server.py              # Main server
├── data/                  # Data directory
│   ├── settings.json      # Configuration
│   ├── sales.json         # Sales records
│   └── sessions.json      # Active sessions
└── venv/                  # Python environment
```

**Windows Clients:**
```
C:\PISONET\
├── dist/                  # Built web app
│   ├── index.html
│   ├── assets/
│   └── ...
├── pisonet_client.py      # (Optional) PyQt wrapper
└── config.js              # Server IP config
```

---

## 🔍 Quick Reference

### Source Code Statistics

| Component | Files | Total Lines | Language |
|-----------|-------|-------------|----------|
| React Client | 11 | ~900 | TypeScript |
| Flask Server | 1 | 286 | Python |
| Documentation | 8 | ~2,200 | Markdown |
| Scripts | 1 | 250 | Bash |
| **Total** | **21** | **~3,636** | - |

### Key Configuration Files

| File | Setting | Default |
|------|---------|---------|
| `data/settings.json` | `business_name` | "PISONET" |
| `data/settings.json` | `coins_per_peso` | 1 |
| `data/settings.json` | `seconds_per_peso` | 300 (5 min) |
| `data/settings.json` | `insert_timeout` | 60 seconds |
| `src/hooks/useServerConnection.ts` | `SERVER_URL` | "http://localhost:5000" |

### Default Values

| Parameter | Value | Description |
|-----------|-------|-------------|
| Admin Password | `123` | Change immediately! |
| API Port | `5000` | Flask server port |
| GPIO Coin Pin | `16` | PA0 on Orange Pi |
| GPIO Relay Pin | `7` | PA6 on Orange Pi |
| Session Timeout | `60` | Seconds to insert coins |
| Heartbeat Interval | `30` | Seconds between pings |

---

## 📝 File Checklist

### Must Have

- [x] `README.md` - Project overview
- [x] `INSTALLATION_GUIDE.md` - Setup instructions
- [x] `orange_pi/server.py` - Flask API server
- [x] `orange_pi_install.sh` - Auto-installer
- [x] `src/App.tsx` - React application
- [x] `src/hooks/*.ts` - Custom hooks
- [x] `src/types/index.ts` - Type definitions

### Should Have

- [x] `QUICK_START.md` - Fast setup
- [x] `HARDWARE_WIRING.md` - Wiring guide
- [x] `API_TESTING_GUIDE.md` - API docs
- [x] `PROJECT_OVERVIEW.md` - Architecture
- [x] `ORANGE_PI_SETUP.md` - Server details
- [x] `FILE_INDEX.md` - This file

### Nice to Have

- [x] `src/components/*.tsx` - Modular UI
- [x] `src/data/mockData.ts` - Demo data
- [x] `requirements.txt` - Dependencies
- [x] `.env.example` - Config template

---

## 🔧 Maintenance

### Regular Backup These Files

```bash
# Critical data files
/opt/pisonet/data/settings.json
/opt/pisonet/data/sales.json
/opt/pisonet/data/sessions.json

# Backup command
tar -czf pisonet_backup_$(date +%Y%m%d).tar.gz /opt/pisonet/data/
```

### Log Locations

| Service | Log Command |
|---------|-------------|
| PISONET Server | `sudo journalctl -u pisonet -f` |
| System | `sudo tail -f /var/log/syslog` |
| Access | `sudo tail -f /opt/pisonet/access.log` |

### Update Procedure

1. **Server Update**:
   ```bash
   cd /opt/pisonet
   git pull
   sudo systemctl restart pisonet
   ```

2. **Client Update**:
   - Replace `dist/` folder
   - Update `config.js` if needed
   - Restart client application

---

## 📞 Support Files

Need help? Check these files:

| Issue | Check This File |
|-------|-----------------|
| Installation problems | `INSTALLATION_GUIDE.md` troubleshooting |
| Hardware not working | `HARDWARE_WIRING.md` testing section |
| API errors | `API_TESTING_GUIDE.md` |
| Understanding system | `PROJECT_OVERVIEW.md` |
| Server config | `ORANGE_PI_SETUP.md` |

---

## 🎓 Learning Path

### Beginner
1. Read `README.md`
2. Follow `QUICK_START.md`
3. Complete `INSTALLATION_GUIDE.md`
4. Reference `HARDWARE_WIRING.md`

### Intermediate
1. Study `PROJECT_OVERVIEW.md`
2. Review `src/App.tsx` source
3. Test with `API_TESTING_GUIDE.md`
4. Customize settings

### Advanced
1. Modify `orange_pi/server.py`
2. Extend React components
3. Integrate hardware sensors
4. Scale to multiple locations

---

## 📊 File Sizes (Approximate)

| File Type | Count | Total Size |
|-----------|-------|------------|
| TypeScript | 11 | ~50 KB |
| Python | 2 | ~15 KB |
| Markdown | 9 | ~180 KB |
| Shell | 1 | ~8 KB |
| Config | 4 | ~5 KB |
| **Total** | **27** | **~258 KB** |

**Built Client App**: ~500 KB (minified + gzipped)
**Server + Data**: ~1 MB

---

## ✅ Verification

To verify all files are present:

```bash
# On Orange Pi
ls -la /opt/pisonet/
# Should see: server.py, data/, venv/

# Check data files
ls -la /opt/pisonet/data/
# Should see: settings.json, sales.json, sessions.json

# On Windows
ls C:\PISONET\
# Should see: dist/, config.js

# Check build
ls C:\PISONET\dist\
# Should see: index.html, assets/
```

---

## 🚀 Next Steps

Now that you know where everything is:

1. **Install**: Follow `INSTALLATION_GUIDE.md`
2. **Configure**: Edit `data/settings.json`
3. **Customize**: Modify branding in client
4. **Deploy**: Copy to all PCs
5. **Monitor**: Use Admin Panel (F10)
6. **Scale**: Add more clients as needed

---

**Questions?** Refer to the appropriate document above or check the troubleshooting sections!