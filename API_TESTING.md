# PISONET API Testing Guide

## 🧪 Complete API Testing & Debugging Guide

---

## Overview

This guide provides comprehensive examples for testing the PISONET API using cURL, Postman, or any HTTP client.

---

## Base Configuration

```
Server Address: 192.168.1.100 (adjust to your Orange Pi IP)
Port: 5000
Protocol: HTTP
Base URL: http://192.168.1.100:5000/api
```

---

## Testing Tools Setup

### Option 1: cURL (Command Line)

**Install** (if not already installed):
```bash
# Ubuntu/Debian
sudo apt-get install curl

# macOS
brew install curl

# Windows (using PowerShell)
# curl is built-in in Windows 10+
```

### Option 2: Postman

**Install** from https://www.postman.com/downloads/

Import the endpoints and test directly from the GUI.

### Option 3: Python requests

```bash
pip3 install requests
```

---

## API Endpoints

### 1. Health Check

**Purpose**: Verify server is online and responding

**Endpoint**:
```
GET /api/health
```

**cURL Command**:
```bash
curl http://192.168.1.100:5000/api/health
```

**Python**:
```python
import requests
response = requests.get('http://192.168.1.100:5000/api/health')
print(response.json())
```

**Expected Response (200 OK)**:
```json
{
  "status": "online",
  "timestamp": "2024-01-15T10:30:45.123456",
  "version": "1.0.0"
}
```

**Debugging**:
- If fails: Check server is running
- If timeout: Check network connectivity
- If 404: Check server URL

---

### 2. Start Coin Session

**Purpose**: Initiate a coin insertion session for a client

**Endpoint**:
```
POST /api/start_coin_session
```

**Request Body**:
```json
{
  "client_id": "PC_ABC123DEF"
}
```

**cURL Command**:
```bash
curl -X POST http://192.168.1.100:5000/api/start_coin_session \
  -H "Content-Type: application/json" \
  -d '{"client_id": "PC_ABC123DEF"}'
```

**Python**:
```python
import requests

data = {
    "client_id": "PC_ABC123DEF"
}

response = requests.post(
    'http://192.168.1.100:5000/api/start_coin_session',
    json=data
)

print(response.json())
```

**Success Response (200 OK)**:
```json
{
  "status": "started",
  "session_id": "coin_PC_ABC123DEF_1705316400",
  "timeout": 60,
  "client_id": "PC_ABC123DEF"
}
```

**Conflict Response (409 Conflict)**:
```json
{
  "status": "busy",
  "message": "Coin slot is currently busy",
  "current_client": "PC_XYZ789"
}
```

**Error Response (400 Bad Request)**:
```json
{
  "status": "error",
  "message": "Missing client_id"
}
```

**Debugging**:
- Conflict (409): Another client is using coin slot, wait and retry
- Bad Request (400): Check client_id is provided
- Timeout: Check relay is activated
- No coins detected: Check GPIO and coin slot wiring

---

### 3. Get Coin Status

**Purpose**: Poll current coin count during insertion session

**Endpoint**:
```
GET /api/coin_status
```

**cURL Command**:
```bash
curl http://192.168.1.100:5000/api/coin_status
```

**Python**:
```python
import requests
response = requests.get('http://192.168.1.100:5000/api/coin_status')
print(response.json())
```

**Response (200 OK)**:
```json
{
  "coins": 2,
  "done": false,
  "busy": true,
  "current_client": "PC_ABC123DEF",
  "elapsed": 5.23
}
```

**Polling Example** (every 500ms):
```python
import requests
import time

client_id = "PC_ABC123DEF"

# Start session
requests.post('http://192.168.1.100:5000/api/start_coin_session',
              json={"client_id": client_id})

# Poll for coins
print("Waiting for coins...")
while True:
    status = requests.get('http://192.168.1.100:5000/api/coin_status').json()
    print(f"Coins: {status['coins']}")
    
    if status['coins'] > 0:
        print("Coins detected! Ready to process")
        break
    
    time.sleep(0.5)
```

**Debugging**:
- Always 0 coins: Check GPIO pin 27 wiring
- Fluctuating counts: Add debouncing to GPIO
- Session not found: Ensure start_coin_session called first

---

### 4. Stop Coin Session

**Purpose**: Finalize coin session and get total coins collected

**Endpoint**:
```
POST /api/stop_coin_session
```

**Request Body**:
```json
{
  "client_id": "PC_ABC123DEF"
}
```

**cURL Command**:
```bash
curl -X POST http://192.168.1.100:5000/api/stop_coin_session \
  -H "Content-Type: application/json" \
  -d '{"client_id": "PC_ABC123DEF"}'
```

**Python**:
```python
import requests

data = {"client_id": "PC_ABC123DEF"}

response = requests.post(
    'http://192.168.1.100:5000/api/stop_coin_session',
    json=data
)

result = response.json()
print(f"Coins: {result['coins']}")
print(f"Amount: ₱{result['amount']}")
```

**Success Response (200 OK)**:
```json
{
  "status": "success",
  "coins": 2,
  "amount": 30,
  "session_id": "coin_PC_ABC123DEF_1705316400"
}
```

**Error Responses**:

**Not authorized (403 Forbidden)**:
```json
{
  "status": "error",
  "message": "Client does not own the current coin session"
}
```

**No active session (400 Bad Request)**:
```json
{
  "status": "error",
  "message": "No active coin session"
}
```

**Complete Transaction Example**:
```python
import requests

client_id = "PC_ABC123DEF"

# 1. Start session
start_result = requests.post(
    'http://192.168.1.100:5000/api/start_coin_session',
    json={"client_id": client_id}
).json()

print(f"✓ Session started: {start_result['session_id']}")

# 2. Wait for coins
print("Insert coins now...")
import time
time.sleep(30)  # Wait 30 seconds

# 3. Get status
status = requests.get(
    'http://192.168.1.100:5000/api/coin_status'
).json()

print(f"✓ Coins detected: {status['coins']}")

# 4. Stop session
stop_result = requests.post(
    'http://192.168.1.100:5000/api/stop_coin_session',
    json={"client_id": client_id}
).json()

print(f"✓ Session stopped")
print(f"  Coins: {stop_result['coins']}")
print(f"  Amount: ₱{stop_result['amount']}")
```

---

### 5. Heartbeat

**Purpose**: Keep-alive signal and client registration

**Endpoint**:
```
POST /api/heartbeat
```

**Request Body**:
```json
{
  "client_id": "PC_ABC123DEF"
}
```

**cURL Command**:
```bash
curl -X POST http://192.168.1.100:5000/api/heartbeat \
  -H "Content-Type: application/json" \
  -d '{"client_id": "PC_ABC123DEF"}'
```

**Response (200 OK)**:
```json
{
  "status": "ok",
  "timestamp": "2024-01-15T10:35:30.456789",
  "client_id": "PC_ABC123DEF"
}
```

**Heartbeat Polling Example** (every 10 seconds):
```python
import requests
import time

client_id = "PC_ABC123DEF"

def send_heartbeat():
    try:
        response = requests.post(
            'http://192.168.1.100:5000/api/heartbeat',
            json={"client_id": client_id}
        )
        return response.status_code == 200
    except:
        return False

# Send heartbeat every 10 seconds
while True:
    if send_heartbeat():
        print(f"✓ Heartbeat sent - {time.strftime('%H:%M:%S')}")
    else:
        print(f"✗ Heartbeat failed - system offline?")
    
    time.sleep(10)
```

---

### 6. Server Status

**Purpose**: Get comprehensive system status and statistics

**Endpoint**:
```
GET /api/status
```

**cURL Command**:
```bash
curl http://192.168.1.100:5000/api/status
```

**Python**:
```python
import requests
response = requests.get('http://192.168.1.100:5000/api/status')
status = response.json()

print(f"Server Status: {status['status']}")
print(f"Version: {status['version']}")
print(f"Active Clients: {status['active_clients']}")
print(f"Total Revenue: ₱{status['sales']['total_revenue']}")
```

**Response (200 OK)**:
```json
{
  "status": "online",
  "timestamp": "2024-01-15T10:40:00.123456",
  "version": "1.0.0",
  "uptime": 3600,
  "active_clients": 3,
  "active_sessions": 1,
  "coin_slot": {
    "busy": false,
    "current_client": null,
    "coins_collected": 0
  },
  "sales": {
    "total_coins": 150,
    "total_revenue": 2250,
    "today_revenue": 1200,
    "transaction_count": 75
  }
}
```

**Dashboard Display Example**:
```python
import requests
import json

def display_dashboard():
    response = requests.get('http://192.168.1.100:5000/api/status')
    status = response.json()
    
    print("╔════════════════════════════════╗")
    print("║      PISONET Dashboard         ║")
    print("╚════════════════════════════════╝")
    print(f"Status: {status['status']}")
    print(f"Active Clients: {status['active_clients']}")
    print(f"Today's Revenue: ₱{status['sales']['today_revenue']}")
    print(f"Total Coins: {status['sales']['total_coins']}")
    print(f"Transactions: {status['sales']['transaction_count']}")

display_dashboard()
```

---

### 7. Sales History

**Purpose**: Retrieve transaction records with optional filtering

**Endpoint**:
```
GET /api/sales?days=1&limit=100
```

**Query Parameters**:
- `days`: Number of days to look back (default: 1)
- `limit`: Max records to return (default: 100)

**cURL Commands**:
```bash
# Get all sales from today
curl "http://192.168.1.100:5000/api/sales?days=1&limit=100"

# Get sales from last 7 days
curl "http://192.168.1.100:5000/api/sales?days=7&limit=500"

# Get all sales (last 30 days)
curl "http://192.168.1.100:5000/api/sales?days=30"
```

**Python**:
```python
import requests

# Get today's sales
response = requests.get('http://192.168.1.100:5000/api/sales',
                       params={'days': 1, 'limit': 100})
sales = response.json()

print(f"Transactions: {sales['count']}")
for transaction in sales['sales']:
    print(f"{transaction['timestamp']}: {transaction['client_id']} - ₱{transaction['amount']}")
```

**Response (200 OK)**:
```json
{
  "sales": [
    {
      "timestamp": "2024-01-15T10:15:30.123456",
      "client_id": "PC_ABC123",
      "coins": 2,
      "duration_seconds": 120,
      "amount": 30
    },
    {
      "timestamp": "2024-01-15T10:35:45.654321",
      "client_id": "PC_XYZ789",
      "coins": 3,
      "duration_seconds": 180,
      "amount": 45
    }
  ],
  "count": 2,
  "period_days": 1
}
```

**Analysis Example**:
```python
import requests
from datetime import datetime

def analyze_sales():
    response = requests.get('http://192.168.1.100:5000/api/sales',
                           params={'days': 7})
    sales = response.json()['sales']
    
    total_revenue = sum(s['amount'] for s in sales)
    avg_transaction = total_revenue / len(sales) if sales else 0
    total_coins = sum(s['coins'] for s in sales)
    
    print(f"Total Revenue (7 days): ₱{total_revenue}")
    print(f"Transactions: {len(sales)}")
    print(f"Average per transaction: ₱{avg_transaction:.2f}")
    print(f"Total Coins: {total_coins}")

analyze_sales()
```

---

### 8. System Reset (Admin Only)

**Purpose**: Emergency reset of coin slot state (localhost only)

**Endpoint**:
```
POST /api/reset
```

**cURL Command**:
```bash
# Only works from server itself
ssh pi@192.168.1.100

curl -X POST http://localhost:5000/api/reset
```

**Response (200 OK)**:
```json
{
  "status": "reset",
  "message": "System reset complete"
}
```

**Error (403 Forbidden)**:
```json
{
  "status": "error",
  "message": "Reset only allowed from localhost"
}
```

---

## Batch Testing Script

### Python Comprehensive Test

```python
#!/usr/bin/env python3
"""PISONET API Comprehensive Test Suite"""

import requests
import time
import json
from datetime import datetime

BASE_URL = "http://192.168.1.100:5000/api"
CLIENT_ID = "TEST_PC_001"

class PISONETTester:
    def __init__(self, base_url, client_id):
        self.base_url = base_url
        self.client_id = client_id
        self.session_id = None
    
    def test_health(self):
        """Test server health check"""
        print("\n🏥 Testing Health Check...")
        try:
            response = requests.get(f"{self.base_url}/health")
            if response.status_code == 200:
                print("✓ Server is online")
                print(f"  Version: {response.json()['version']}")
                return True
            else:
                print(f"✗ Health check failed: {response.status_code}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def test_start_session(self):
        """Test starting coin session"""
        print("\n💰 Testing Start Coin Session...")
        try:
            response = requests.post(
                f"{self.base_url}/start_coin_session",
                json={"client_id": self.client_id}
            )
            
            if response.status_code == 200:
                data = response.json()
                self.session_id = data['session_id']
                print(f"✓ Session started: {self.session_id}")
                return True
            elif response.status_code == 409:
                print(f"✗ Coin slot busy: {response.json()['current_client']}")
                return False
            else:
                print(f"✗ Error: {response.json()}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def test_coin_status(self):
        """Test getting coin status"""
        print("\n📊 Testing Coin Status...")
        try:
            response = requests.get(f"{self.base_url}/coin_status")
            if response.status_code == 200:
                data = response.json()
                print(f"✓ Coins: {data['coins']}")
                print(f"  Busy: {data['busy']}")
                return True
            else:
                print(f"✗ Error: {response.json()}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def test_stop_session(self):
        """Test stopping coin session"""
        print("\n⏹️  Testing Stop Coin Session...")
        try:
            response = requests.post(
                f"{self.base_url}/stop_coin_session",
                json={"client_id": self.client_id}
            )
            
            if response.status_code == 200:
                data = response.json()
                print(f"✓ Session stopped")
                print(f"  Coins: {data['coins']}")
                print(f"  Amount: ₱{data['amount']}")
                return True
            else:
                print(f"✗ Error: {response.json()}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def test_heartbeat(self):
        """Test heartbeat"""
        print("\n❤️  Testing Heartbeat...")
        try:
            response = requests.post(
                f"{self.base_url}/heartbeat",
                json={"client_id": self.client_id}
            )
            
            if response.status_code == 200:
                print("✓ Heartbeat sent successfully")
                return True
            else:
                print(f"✗ Error: {response.json()}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def test_status(self):
        """Test server status"""
        print("\n🔍 Testing Server Status...")
        try:
            response = requests.get(f"{self.base_url}/status")
            if response.status_code == 200:
                data = response.json()
                print("✓ Server status retrieved")
                print(f"  Status: {data['status']}")
                print(f"  Active Clients: {data['active_clients']}")
                print(f"  Today Revenue: ₱{data['sales']['today_revenue']}")
                return True
            else:
                print(f"✗ Error: {response.json()}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def test_sales(self):
        """Test sales history"""
        print("\n📈 Testing Sales History...")
        try:
            response = requests.get(
                f"{self.base_url}/sales",
                params={'days': 1, 'limit': 10}
            )
            
            if response.status_code == 200:
                data = response.json()
                print(f"✓ Sales retrieved")
                print(f"  Count: {data['count']}")
                if data['sales']:
                    print(f"  Latest: {data['sales'][-1]['timestamp']}")
                return True
            else:
                print(f"✗ Error: {response.json()}")
                return False
        except Exception as e:
            print(f"✗ Error: {e}")
            return False
    
    def run_all_tests(self):
        """Run all tests"""
        print("╔════════════════════════════════╗")
        print("║   PISONET API Test Suite       ║")
        print("╚════════════════════════════════╝")
        
        results = {
            "Health": self.test_health(),
            "Start Session": self.test_start_session(),
            "Coin Status": self.test_coin_status(),
            "Stop Session": self.test_stop_session(),
            "Heartbeat": self.test_heartbeat(),
            "Status": self.test_status(),
            "Sales": self.test_sales(),
        }
        
        print("\n╔════════════════════════════════╗")
        print("║   Test Results Summary         ║")
        print("╚════════════════════════════════╝")
        
        passed = sum(1 for v in results.values() if v)
        total = len(results)
        
        for test, result in results.items():
            status = "✓" if result else "✗"
            print(f"{status} {test}")
        
        print(f"\nPassed: {passed}/{total}")
        
        if passed == total:
            print("\n🎉 All tests passed!")
        else:
            print(f"\n⚠️  {total - passed} tests failed")

if __name__ == "__main__":
    tester = PISONETTester(BASE_URL, CLIENT_ID)
    tester.run_all_tests()
```

**Run the test**:
```bash
python3 api_test.py
```

---

## Performance Testing

### Load Test (Multiple Concurrent Clients)

```python
import requests
import concurrent.futures
import time

def simulate_client(client_num):
    """Simulate a single client"""
    client_id = f"LOAD_TEST_PC_{client_num:03d}"
    base_url = "http://192.168.1.100:5000/api"
    
    try:
        # Start session
        start_time = time.time()
        requests.post(f"{base_url}/start_coin_session",
                     json={"client_id": client_id})
        
        # Poll coin status
        for _ in range(3):
            requests.get(f"{base_url}/coin_status")
            time.sleep(0.2)
        
        # Stop session
        requests.post(f"{base_url}/stop_coin_session",
                     json={"client_id": client_id})
        
        elapsed = time.time() - start_time
        return f"Client {client_num}: {elapsed:.2f}s"
    
    except Exception as e:
        return f"Client {client_num}: ERROR - {e}"

def run_load_test(num_clients=10):
    """Run load test with multiple concurrent clients"""
    print(f"Running load test with {num_clients} concurrent clients...")
    
    with concurrent.futures.ThreadPoolExecutor(max_workers=num_clients) as executor:
        results = executor.map(simulate_client, range(1, num_clients + 1))
        
        for result in results:
            print(result)

if __name__ == "__main__":
    run_load_test(10)
```

---

## Debugging Tips

### Enable Server Debug Logging

```python
# In pisonet_server.py
app.config['DEBUG'] = True
app.logger.setLevel(logging.DEBUG)
```

### View Logs

```bash
# Real-time logs
sudo journalctl -u pisonet -f

# Last 50 lines
sudo journalctl -u pisonet -n 50

# Since last hour
sudo journalctl -u pisonet --since "1 hour ago"
```

### Test Network Connectivity

```bash
# Ping server
ping 192.168.1.100

# Check if port is open
nc -zv 192.168.1.100 5000

# Monitor network traffic
sudo tcpdump -i eth0 port 5000
```

---

## Common Issues & Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| Connection refused | Server not running | `sudo systemctl start pisonet` |
| 404 Not Found | Wrong URL | Check base URL and endpoint |
| 409 Conflict | Coin slot busy | Wait for timeout or call reset |
| Timeout | Network issue | Check connectivity: `ping 192.168.1.100` |
| No coins detected | GPIO issue | Check wiring and test GPIO directly |
| Invalid JSON | Request format | Ensure proper JSON in request body |

---

## Next Steps

1. ✅ Test all endpoints systematically
2. ✅ Run comprehensive test suite
3. ✅ Verify data persistence
4. ✅ Test under load
5. ✅ Monitor server logs
6. ✅ Deploy to production

See **[PISONET_SETUP_GUIDE.md](PISONET_SETUP_GUIDE.md)** for more information.
