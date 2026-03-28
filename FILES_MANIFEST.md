# PISONET Project Files Manifest

## Complete File Listing & Descriptions

---

## 📋 Source Code Files

### React Components (Windows Client UI)

#### `src/App.tsx` (519 lines)
**Main React component and application orchestrator**

Responsibilities:
- State management for all UI screens
- Timer logic and countdown
- Coin insertion flow management
- Admin panel state
- API integration
- Sound effect generation
- Keyboard shortcut handling
- Fullscreen lock control

Key exports:
- `App` - Main component
- `playSound()` - Audio utility

---

#### `src/components/LockedScreen.tsx` (75 lines)
**Locked state UI component**

Display:
- "INSERT COINS" button
- Current system status (IDLE)
- Rate information
- System name and branding
- Animated background

Props:
- `onInsertMoney: () => void`
- `settings: ClientSettings`

---

#### `src/components/InsertCoinMode.tsx` (115 lines)
**Coin insertion UI component**

Display:
- "INSERT COINS NOW" or "COINS DETECTED!" title
- Countdown timer (60s)
- Coins and time available
- Action buttons (READY, START PLAYING, CANCEL)
- Warning message

Props:
- `mode: SystemState`
- `countdown: number`
- `credits: number`
- `coinValue: number`
- Various callbacks

---

#### `src/components/ActiveSession.tsx` (130 lines)
**Active session timer UI component**

Display:
- Playing status badge
- Large timer display (MM:SS)
- Color-coded warnings (yellow <5min, red <1min)
- Progress bar
- Session information
- Client ID

Features:
- Animated blinking on critical time
- Auto-color based on remaining time
- System connection indicator

---

#### `src/components/AdminPanel.tsx` (380 lines)
**Administrator control panel**

Features:
- Password protection
- Three tabs: Dashboard, Settings, Control

Dashboard:
- System status
- Server connection info
- Current state and time

Settings:
- System name customization
- Coin value configuration
- Server URL setup
- Brand color picker

Control:
- Force unlock/stop session
- Add time (+1m, +5m, +10m, +15m)
- System information display

Props:
- Authentication and callback functions
- Settings management

---

### React Hooks (Reusable Logic)

#### `src/hooks/useServerAPI.ts` (95 lines)
**API communication hook**

Functions:
- `startCoinSession()` - POST /start_coin_session
- `getCoinStatus()` - GET /coin_status
- `stopCoinSession()` - POST /stop_coin_session
- `sendHeartbeat()` - POST /heartbeat

Returns:
- Promises with server responses
- Error handling for network issues

---

#### `src/hooks/useKeyboardShortcuts.ts` (80 lines)
**Keyboard security hook**

Blocks:
- Alt+Tab (task switching)
- Alt+F4 (close window)
- Windows key (system menu)
- Ctrl+Esc (start menu)
- Ctrl+Alt+Delete (task manager)
- Ctrl+Shift+Esc (task manager)
- F11 (fullscreen toggle)
- F12 (developer tools)
- Ctrl+I, Ctrl+J (dev tools)
- Ctrl+Shift+C (inspector)

Allows:
- F10 (admin panel)

---

#### `src/hooks/useLockScreen.ts` (55 lines)
**Fullscreen lock hook**

Features:
- Requests fullscreen mode
- Prevents right-click context menu
- Mouse boundary detection
- Dynamic activation based on state

---

### Type Definitions

#### `src/types.ts` (45 lines)
**TypeScript type definitions**

Types defined:
- `SystemState` - UI state types (LOCKED, INSERT_MODE, CREDIT_READY, ACTIVE_SESSION)
- `ClientSettings` - Configuration object
- `ServerResponse` - API responses
- `CoinStatus` - Coin detection status
- `SessionData` - Session information
- `SalesRecord` - Transaction record

---

### Styling

#### `src/index.css` (Minimal)
**Global styles**

- Tailwind CSS imports
- Base styling

---

#### `src/main.tsx` (15 lines)
**React entry point**

- Mounts App to root element
- Client-side rendering

---

## 🖥️ Backend Server Files

### `pisonet_server.py` (570 lines)
**Orange Pi Flask API server**

Features:
- Flask REST API
- GPIO control (relay, coin detection)
- Session management
- Sales tracking
- JSON persistence
- CORS support
- Thread-safe operations

Endpoints:
1. `GET /api/health` - Health check
2. `POST /api/start_coin_session` - Begin coin insertion
3. `GET /api/coin_status` - Poll coin count
4. `POST /api/stop_coin_session` - Finalize transaction
5. `POST /api/heartbeat` - Keep-alive signal
6. `GET /api/status` - System status
7. `GET /api/sales` - Sales history
8. `POST /api/reset` - Emergency reset (localhost only)

Hardware Control:
- GPIO 17 - Relay control
- GPIO 27 - Coin pulse detection
- 12V relay activation/deactivation

Data Storage:
- `pisonet_data/sessions.json` - Client sessions
- `pisonet_data/sales.json` - Transaction history
- `pisonet_data/settings.json` - Configuration

---

## 📦 Configuration Files

### `package.json` (30 lines)
**Node.js project configuration**

Contains:
- Project metadata
- npm scripts (dev, build, preview)
- Dependencies: React, React-DOM, Tailwind CSS
- Dev dependencies: Vite, TypeScript, Tailwind CSS Vite plugin

---

### `vite.config.ts` (20 lines)
**Vite build configuration**

Plugins:
- React plugin for JSX
- Tailwind CSS plugin
- Single-file output plugin

---

### `tsconfig.json` (25 lines)
**TypeScript configuration**

Settings:
- ES2020 target
- JSX support
- Module resolution
- Strict type checking

---

### `tailwind.config.ts` (15 lines)
**Tailwind CSS configuration**

Extends:
- Default theme
- Content paths for purging

---

### `index.html` (20 lines)
**HTML entry point**

Contains:
- Root div for React
- Meta tags for viewport
- Script tag for main.tsx

---

### `requirements.txt` (10 lines)
**Python dependencies**

Runtime:
- Flask 2.3.3
- Flask-CORS 4.0.0
- python-dotenv 1.0.0

Optional:
- RPi.GPIO (for real hardware)
- gunicorn (for production)

---

## 🚀 Installation & Setup Scripts

### `install_server.sh` (250 lines)
**Automated Orange Pi server installation**

Steps:
1. System package update
2. Python and dependencies installation
3. Python package installation (Flask, etc)
4. Directory creation
5. Server file setup
6. .env configuration
7. systemd service creation
8. File permissions setup
9. Optional RPi.GPIO installation
10. Firewall configuration
11. Service startup

Output:
- Installed dependencies
- Created systemd service
- Opens port 5000
- Optional auto-start

---

## 📚 Documentation Files

### `README.md` (500+ lines)
**Project overview and quick start**

Sections:
- Feature overview
- System architecture diagram
- Installation instructions
- Usage guide (for users and admins)
- API reference
- File structure
- Development guide
- Security features
- Data files info
- Configuration guide
- Troubleshooting

Audience: Everyone (end users, admins, developers)

---

### `PISONET_SETUP_GUIDE.md` (800+ lines)
**Comprehensive setup and configuration guide**

Sections:
- System overview with diagrams
- Hardware requirements
- Orange Pi server setup (7 steps)
- Windows client installation
- Configuration (system and files)
- Complete API reference
- Troubleshooting guide
- Performance optimization
- Backup & recovery
- Security notes
- Additional resources

Audience: System administrators, installers

---

### `HARDWARE_WIRING.md` (600+ lines)
**Complete hardware wiring and connection guide**

Sections:
- Orange Pi pinout diagram
- Hardware component specifications
- Detailed wiring schematic
- Step-by-step wiring instructions
- Testing procedures
- Common issues and solutions
- Safety precautions
- Parts list with costs
- ASCII schematic diagrams
- Quick reference pinout

Audience: Hardware technicians, electricians

---

### `API_TESTING.md` (900+ lines)
**API testing, debugging, and examples**

Sections:
- Base configuration
- Testing tools setup (cURL, Postman, Python)
- All endpoints with examples:
  - cURL commands
  - Python code
  - Expected responses
  - Error cases
  - Debugging tips
- Batch testing scripts
- Performance testing examples
- Load testing code
- Common issues and solutions

Audience: Developers, API testers

---

### `PROJECT_SUMMARY.md` (600+ lines)
**Project structure and feature overview**

Sections:
- What you get (features)
- Project file listing
- Directory structure
- Quick start guide
- System architecture
- Data storage information
- Security features
- Technology stack
- System specifications
- Workflow examples
- Documentation guide
- Installation summary
- Feature checklist
- Support resources
- Success criteria

Audience: Project managers, developers, admins

---

### `FILES_MANIFEST.md` (This file, 350+ lines)
**Complete file listing and descriptions**

Sections:
- Source code descriptions
- Configuration file explanations
- Documentation file summaries
- Build artifacts
- File statistics and metrics

Audience: Developers, documentation reviewers

---

## 🔨 Build Artifacts

### `dist/` (Generated by build)
**Production-ready build output**

Files:
- `dist/index.html` - Single-file bundled application (~246KB, gzip ~72KB)
  - Inlined React application
  - Bundled CSS
  - All dependencies included
  - Can be served directly by Flask

Generated during: `npm run build`

---

### `node_modules/` (Generated by npm)
**Node.js package dependencies**

Contains:
- React & React-DOM
- Vite build tool
- Tailwind CSS
- TypeScript
- All transitive dependencies

Generated during: `npm install`

---

## 📊 File Statistics

### Source Code

| Category | Files | Lines | Size |
|----------|-------|-------|------|
| Components | 4 | 700 | ~25KB |
| Hooks | 3 | 230 | ~8KB |
| Types | 1 | 45 | ~1.5KB |
| Server | 1 | 570 | ~20KB |
| Main App | 1 | 519 | ~18KB |
| **Total** | **10** | **2,064** | **~72.5KB** |

### Documentation

| File | Lines | Size |
|------|-------|------|
| README.md | 500+ | ~28KB |
| PISONET_SETUP_GUIDE.md | 800+ | ~45KB |
| HARDWARE_WIRING.md | 600+ | ~35KB |
| API_TESTING.md | 900+ | ~52KB |
| PROJECT_SUMMARY.md | 600+ | ~35KB |
| FILES_MANIFEST.md | 350+ | ~20KB |
| **Total** | **3,750+** | **~215KB** |

### Configuration

| File | Type | Size |
|------|------|------|
| package.json | JSON | ~1KB |
| vite.config.ts | TypeScript | ~1KB |
| tsconfig.json | JSON | ~1KB |
| tailwind.config.ts | TypeScript | ~1KB |
| index.html | HTML | ~1KB |
| requirements.txt | Text | ~0.5KB |
| install_server.sh | Bash | ~10KB |
| **Total** | - | **~16KB** |

### Build Output

| File | Size | Gzip |
|------|------|------|
| dist/index.html | 245.93 KB | 71.91 KB |
| Built modules | 37 | - |

---

## 🗂️ Directory Tree

```
pisonet/
├── src/
│   ├── App.tsx                      (519 lines, main component)
│   ├── types.ts                     (45 lines, type defs)
│   ├── main.tsx                     (15 lines, entry)
│   ├── index.css                    (base styles)
│   ├── components/
│   │   ├── LockedScreen.tsx         (75 lines)
│   │   ├── InsertCoinMode.tsx       (115 lines)
│   │   ├── ActiveSession.tsx        (130 lines)
│   │   └── AdminPanel.tsx           (380 lines)
│   └── hooks/
│       ├── useServerAPI.ts          (95 lines)
│       ├── useKeyboardShortcuts.ts  (80 lines)
│       └── useLockScreen.ts         (55 lines)
│
├── pisonet_server.py                (570 lines, Flask API)
├── install_server.sh                (250 lines, installer)
├── requirements.txt                 (10 lines, Python deps)
│
├── index.html                       (HTML entry)
├── package.json                     (npm config)
├── vite.config.ts                  (build config)
├── tsconfig.json                   (TypeScript config)
├── tailwind.config.ts              (CSS config)
│
├── README.md                        (500+ lines)
├── PISONET_SETUP_GUIDE.md          (800+ lines)
├── HARDWARE_WIRING.md              (600+ lines)
├── API_TESTING.md                  (900+ lines)
├── PROJECT_SUMMARY.md              (600+ lines)
├── FILES_MANIFEST.md               (350+ lines, this file)
│
├── dist/                           (GENERATED - build output)
│   └── index.html                 (245KB, single-file app)
│
└── node_modules/                   (GENERATED - dependencies)
    └── (React, Vite, Tailwind, etc.)
```

---

## 🚀 How to Use These Files

### To Start Development
1. Read: `README.md`
2. Install: `npm install`
3. Run: `npm run dev`
4. Edit: `src/App.tsx` and components

### To Deploy Server
1. SSH into Orange Pi
2. Run: `bash install_server.sh`
3. Check: `systemctl status pisonet`
4. Test: `curl http://localhost:5000/api/health`

### To Build for Production
1. Run: `npm run build`
2. Deploy: `dist/index.html` to Orange Pi
3. Serve via Flask static files

### To Test APIs
1. Read: `API_TESTING.md`
2. Use: cURL, Postman, or Python
3. Test each endpoint systematically

### To Setup Hardware
1. Read: `HARDWARE_WIRING.md`
2. Connect: Relay, coin slot, power supplies
3. Test: GPIO pins and relay functionality

---

## 📋 File Dependencies

```
App.tsx
  ├── imports: components/LockedScreen
  ├── imports: components/InsertCoinMode
  ├── imports: components/ActiveSession
  ├── imports: components/AdminPanel
  ├── imports: hooks/useServerAPI
  ├── imports: hooks/useKeyboardShortcuts
  ├── imports: hooks/useLockScreen
  └── imports: types.ts

pisonet_server.py
  ├── requires: Flask
  ├── requires: Flask-CORS
  ├── requires: python-dotenv
  ├── optional: RPi.GPIO
  └── creates: pisonet_data/*.json

install_server.sh
  ├── runs: apt-get
  ├── runs: pip3
  └── creates: systemd service

All components
  └── depend on: types.ts
```

---

## ✅ Completeness Checklist

- [x] Frontend UI (4 components)
- [x] React hooks (3 custom hooks)
- [x] Type definitions
- [x] Backend API (8 endpoints)
- [x] Hardware control (GPIO)
- [x] Data persistence (JSON)
- [x] Configuration system
- [x] Installation script
- [x] Build configuration
- [x] Full documentation (6 guides)
- [x] API testing guide
- [x] Hardware wiring guide
- [x] Security features
- [x] Sound effects
- [x] Admin panel
- [x] Multi-client support
- [x] Error handling
- [x] TypeScript types

---

## 🎯 File Organization Summary

| Purpose | Files | Location |
|---------|-------|----------|
| Application Code | 10 | src/ |
| Configuration | 6 | root/ |
| Server | 3 | root/ |
| Documentation | 6 | root/ |
| Build Output | 1 | dist/ |
| Dependencies | ? | node_modules/ |

---

## 📈 Metrics

- **Total Lines of Code**: ~2,000 (frontend & backend)
- **Total Documentation**: ~3,700 lines
- **Total Components**: 4 React components
- **Total Hooks**: 3 custom hooks
- **Total API Endpoints**: 8
- **Build Size**: 245KB (72KB gzip)
- **Uncompressed Package**: ~72KB

---

**All files are production-ready and fully documented!** 

Start exploring from [README.md](README.md) →
