# 🔌 PISONET Hardware Wiring Guide

## Components Needed

| Component | Specification | Purpose |
|-----------|--------------|---------|
| Orange Pi | Orange Pi One (1GB) | Main controller |
| Relay Module | 5V single channel | Power gate for coin slot |
| Coin Slot | 12V DC, pulse output | Accept coins |
| Power Supply 1 | 5V/2A (Micro USB) | Orange Pi power |
| Power Supply 2 | 12V/2A | Coin slot power |
| Jumper Wires | Female-to-female | Connections |
| Resistor | 270Ω (optional) | LED current limit |

---

## Orange Pi GPIO Pinout (26-pin header)

```
                    Front of Orange Pi
                          ┌───┐
                     3.3V │1 2│ 5V          
            GPIO PA12 (3) │3 4│ 5V
            GPIO PA11 (5) │6 7│ GPIO PA6 ◄── Used (Relay)
                     GND  │8 9│ GPIO PG7
         GPIO PG6    (11) │  10│ GPIO PG8
         GPIO PG9    (13) │12  │ GPIO PA1 ◄── Used (LED)
                     GND  │14 15│ GPIO PA0
         GPIO PA3    (17) │18 19│ GPIO PA2
                     GND  │20 21│ GPIO PA13
         GPIO PA14   (23) │24 25│ GPIO PA15
                     GND  │26   │
                          └───┘

Legend:
  ◄── Used for PISONET
  Numbers in () are GPIO numbers
```

---

## Complete Wiring Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                        COMPLETE SYSTEM                          │
└─────────────────────────────────────────────────────────────────┘

    ┌──────────────┐                    ┌──────────────┐
    │  5V Power    │                    │  12V Power   │
    │   Supply     │                    │   Supply     │
    │  (for OPI)   │                    │ (for Coin)   │
    └──────┬───────┘                    └──────┬───────┘
           │                                    │
           │ Micro USB                          │
           │                                    │
    ┌──────▼───────┐                    ┌──────▼───────┐
    │              │                    │              │
    │  Orange Pi   │                    │    Relay     │
    │              │                    │   Module     │
    │  GPIO 7  ────┼────────────────────► IN1          │
    │              │                    │              │
    │  GPIO 6  ────┼────────────────────► GND          │
    │  (Ground)    │                    │              │
    │              │        ┌───────────┼──► COM       │
    │  GPIO 12 ────┼──270Ω──┘           │              │
    │              │                    │   NC    NO   │
    │  GPIO 16 ◄───┼────────────────────┤    ╱╲╱╲     │
    │              │                    │   ╱    ╲    │
    │              │                    │  ╱      ╲   │
    └──────────────┘                    │ │        │  │
           │                            │ │        │  │
           │                            │ │        │  │
           │                            └─┤        │  │
           │                              │        │  │
    ┌──────▼───────┐                      │        │  │
    │  Coin Slot   │◄─────────────────────┘        │  │
    │              │                               │  │
    │  LED+   ◄────┼───────────────────────────────┘  │
    │              │                                  │
    │  Signal ◄────┼──────────────────────────────────┘
    │              │
    │  GND    ◄────┼──────┐
    │              │      │
    │  12V+   ◄────┘      │
    │              │       │
    └──────────────┘       │
                           │
                    ┌──────▼───────┐
                    │  12V Return  │
                    │   (Ground)   │
                    └──────────────┘
```

---

## Step-by-Step Wiring

### Step 1: Orange Pi to Relay

```
Orange Pi           Relay Module
─────────           ────────────
GPIO 7      ─────►  IN1 (Signal)
GPIO 6      ─────►  GND (Ground)
5V (Pin 2)  ─────►  VCC (Power)
```

**Purpose**: Relay controls 12V power to coin slot

---

### Step 2: Orange Pi to Coin Slot (Signal)

```
Orange Pi           Coin Slot
─────────           ─────────
GPIO 16     ◄─────  SIGNAL
GPIO 6      ─────►  GND
```

**Purpose**: Detects when coin is inserted (pulse signal)

---

### Step 3: Orange Pi to Coin Slot (LED)

```
Orange Pi                      Coin Slot
─────────                      ─────────
GPIO 12     ───270Ω resistor──► LED+
GPIO 6      ──────────────────► GND
```

**Purpose**: Controls LED on coin slot (optional visual feedback)

---

### Step 4: Power Supply to Relay

```
12V Power Supply        Relay Module        Coin Slot
────────────────        ────────────        ─────────
Positive (+)    ──────► COM (Common)
                        NC (Normally Closed)
                        NO (Normally Open) ─► 12V+ (Power)
                                               
Negative (-)    ─────────────────────────────► GND
```

**Purpose**: 12V power only flows to coin slot when relay is activated

---

## Connection Table

| From | Pin | To | Pin | Wire Color |
|------|-----|----|-----|------------|
| Orange Pi | GPIO 7 | Relay | IN1 | Orange |
| Orange Pi | GPIO 6 | Relay | GND | Black |
| Orange Pi | 5V | Relay | VCC | Red |
| Orange Pi | GPIO 16 | Coin Slot | Signal | Yellow |
| Orange Pi | GPIO 6 | Coin Slot | GND | Black |
| Orange Pi | GPIO 12 | Resistor | One end | Green |
| Resistor | Other end | Coin Slot | LED+ | Green |
| 12V PSU | + | Relay | COM | Red |
| 12V PSU | - | Coin Slot | GND | Black |
| Relay | NO | Coin Slot | 12V+ | Red |

---

## Coin Slot Settings

### Typical Coin Slot DIP Switches

```
┌─────────────────────────────────┐
│    COIN SLOT CONFIGURATION      │
├─────────────────────────────────┤
│ SW1  SW2  SW3  SW4  │ Function  │
├─────────────────────────────────┤
│ OFF  OFF  OFF  OFF  │ 1 pulse/1P│
│ ON   OFF  OFF  OFF  │ 1 pulse/2P│
│ OFF  ON   OFF  OFF  │ 1 pulse/5P│
│ ON   ON   OFF  OFF  │ 1 pulse/10P│
├─────────────────────────────────┤
│ SW5                 │ Normally  │
│ OFF                 │ Open (NO) │
│ ON                  │ Closed(NC)│
├─────────────────────────────────┤
│ SW6                 │ Speed     │
│ OFF                 │ Fast      │
│ ON                  │ Slow      │
├─────────────────────────────────┤
│ SW7  SW8            │ Timing    │
│ OFF  OFF            │ 50ms      │
│ ON   OFF            │ 100ms     │
│ OFF  ON             │ 200ms     │
│ ON   ON             │ 300ms     │
└─────────────────────────────────┘

Recommended Settings:
- SW1-SW4: OFF OFF OFF OFF (1 coin = 1 pulse)
- SW5: OFF (Normally Open)
- SW6: OFF (Fast response)
- SW7-SW8: ON OFF (100ms pulse width)
```

---

## Testing Connections

### Test 1: Relay Only

```bash
# SSH to Orange Pi
python3 << 'PYEOF'
from periphery import GPIO
import time

relay = GPIO('/dev/gpiochip0', 7, 'out')
print("Relay OFF")
relay.write(False)
time.sleep(1)

print("Relay ON - You should hear click")
relay.write(True)
time.sleep(3)

print("Relay OFF")
relay.write(False)
relay.close()
print("Test complete")
PYEOF
```

**Expected**: Click sound when relay activates

---

### Test 2: Coin Detection

```bash
# Continuous monitoring
python3 << 'PYEOF'
from periphery import GPIO
import time

coin = GPIO('/dev/gpiochip0', 16, 'in')
print("Monitoring coin slot... Insert a coin!")
print("Press Ctrl+C to stop")

last = True
count = 0
try:
    while True:
        current = coin.read()
        if not current and last:  # Falling edge (active low)
            count += 1
            print(f"Coin detected! Total: {count}")
        last = current
        time.sleep(0.01)
except KeyboardInterrupt:
    coin.close()
    print(f"\nTotal coins: {count}")
PYEOF
```

**Expected**: Message appears when coin is inserted

---

### Test 3: Full System

```bash
# Start server
sudo systemctl start pisonet

# Watch logs
sudo journalctl -u pisonet -f &

# Test API
curl -X POST http://localhost:5000/start_coin_session \
  -H "Content-Type: application/json" \
  -d '{"client_id": "test"}'

# Relay should click ON
# Insert coin
# Check status
curl http://localhost:5000/coin_status

# Should show coins counted
# Stop session
curl -X POST http://localhost:5000/stop_coin_session

# Relay should click OFF
```

---

## Common Wiring Issues

| Issue | Cause | Solution |
|-------|-------|----------|
| Relay doesn't click | Wrong GPIO or no power | Check VCC, GND, IN1 connections |
| Coin not detected | Wrong GPIO or bad signal | Check signal wire, use pull-up |
| Random coin counts | Noise on signal line | Add 0.1µF capacitor, check grounding |
| LED doesn't work | Wrong polarity or no resistor | Check LED+/-, add 270Ω resistor |
| Coin slot no power | Relay not switching | Check 12V wiring, relay contacts |
| False triggers | EMI interference | Shield signal cable, add ferrite bead |

---

## Safety Notes

⚠️ **IMPORTANT**:

1. **Power Off** when making connections
2. **Double-check** polarity before powering on
3. **Use proper gauge** wire for 12V (minimum 22 AWG)
4. **Fuse protection** recommended on 12V line
5. **Ground everything** to common point
6. **Test incrementally** - relay first, then coin slot
7. **Keep 12V and 5V separate** except at common ground

---

## Photo Reference Guide

```
Step 1: Connect Relay to Orange Pi
┌─────────────────┐
│  Orange Pi      │
│  ┌───┬───┬───┐  │
│  │ 5V│GND│GP7│  │ GPIO 7 (orange) → Relay IN1
│  └───┴───┴───┘  │ GND (black) → Relay GND
│                 │ 5V (red) → Relay VCC
└─────────────────┘

Step 2: Connect Coin Slot Signal
┌─────────────────┐     ┌─────────────┐
│  Orange Pi      │     │ Coin Slot   │
│  ┌───┬───┐      │     │ ┌─────────┐ │
│  │GND│GP16│     │     │ │SIGNAL   │◄┼── GPIO 16 (yellow)
│  └───┴───┘      │     │ │GND      │◄┼── GND (black)
└─────────────────┘     │ └─────────┘ │
                        └─────────────┘

Step 3: Power Wiring
┌──────────────┐      ┌───────────┐      ┌─────────────┐
│ 12V PSU      │      │  Relay    │      │ Coin Slot   │
│  (+) ────────┼──────┼─► COM     │      │             │
│              │      │     NO ───┼──────┼─► 12V+      │
│  (-) ────────┼──────┼───────────┴──────┼─► GND       │
└──────────────┘      └──────────────────┴─────────────┘
```

---

## Bill of Materials

| Item | Qty | Est. Cost (USD) |
|------|-----|-----------------|
| Orange Pi One | 1 | $15-20 |
| 16GB Micro SD | 1 | $8 |
| 5V/2A PSU | 1 | $8 |
| Relay Module 5V | 1 | $3 |
| Coin Slot 12V | 1 | $25-40 |
| 12V/2A PSU | 1 | $10 |
| Jumper Wires (40pcs) | 1 | $5 |
| 270Ω Resistors (10pcs) | 1 | $1 |
| Ethernet Cable | 1 | $5 |
| Project Enclosure | 1 | $10 |
| **Total** | | **~$90-115** |

---

## Schematic Symbol Reference

```
Orange Pi Pin:
┌───┐
│ ● │  GPIO Pin
└───┘

Relay:
    COM
     │
    ╱╲
   ╱  ╲  Coil
  │    │
  NC   NO

Coin Slot:
┌────────────┐
│  [ COIN ]  │
│     ↓      │
│  ┌──────┐  │
│  │SIGNAL│──┤
│  │ GND  │──┤
│  │ 12V+ │──┤
│  │ LED+ │──┤
│  └──────┘  │
└────────────┘
```

---

Need help? Check the troubleshooting section or refer to the component datasheets.