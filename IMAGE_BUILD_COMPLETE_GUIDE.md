# 🖼️ Complete Image Building System

## 📋 What You Now Have

You have **two options** for installing PISONET server on Orange Pi:

### Option A: Flash Pre-Built Image (Easiest for End Users)
**Time**: 15 minutes  
**Skill**: Beginner  
**Files Needed**:
- `pisonet-server-v1.0.img.xz` (2-3 GB)
- BalenaEtcher or Win32DiskImager

### Option B: Automated Setup Script (Easiest for You to Create)
**Time**: 10 minutes  
**Skill**: Intermediate  
**Files Needed**:
- Fresh Armbian image
- `orange_pi_autosetup.sh` (5 KB)

---

## 🎯 Creating Your Distributable Image

### For Image Distributors (You)

Follow these steps to create a flashable `.img.xz` file:

#### Method 1: Use Build Script (Recommended)

**Requirements**: Linux PC or VM (Ubuntu)

```bash
# 1. Get a configured Orange Pi SD card
#    - Flash Armbian
#    - Run orange_pi_autosetup.sh
#    - Configure everything
#    - Test thoroughly

# 2. Insert SD card into Linux PC

# 3. Download build script
wget https://your-server.com/build-pisonet-image.sh
chmod +x build-pisonet-image.sh

# 4. Run builder
sudo ./build-pisonet-image.sh

# 5. Follow prompts
#    - Select SD card device
#    - Confirm size
#    - Choose shrink/compression

# 6. Done! Find your image in ./pisonet-images/
#    - pisonet-server-v1.0.img.xz
#    - README.txt
#    - Checksums
```

**Output Files**:
```
pisonet-images/
├── pisonet-server-v1.0.img.xz      # Compressed image (2-3 GB)
├── pisonet-server-v1.0.img.xz.sha256  # Checksum
├── pisonet-server-v1.0.img         # Raw image (if kept)
└── README.txt                      # Flash instructions
```

#### Method 2: Manual Process

If you prefer manual control:

```bash
# 1. Insert configured SD card
# 2. Find device
lsblk

# 3. Create raw image (adjust count based on used space)
sudo dd if=/dev/sdX of=pisonet-server.img bs=4M status=progress

# 4. Shrink (optional but recommended)
#    - Mount with losetup
#    - resize2fs -M
#    - parted resizepart
#    - truncate

# 5. Compress
xz -v -T0 pisonet-server.img

# 6. Distribute pisonet-server.img.xz
```

---

## 📦 For Image Users (Your Customers/Clients)

### Simple 3-Step Process

#### Step 1: Download & Extract
- Get `pisonet-server-v1.0.img.xz`
- (Optional) Extract with 7-Zip if using Win32DiskImager

#### Step 2: Flash SD Card

**Using BalenaEtcher (Easiest)**:
1. Download from etcher.io
2. Insert SD card
3. Select `.img.xz` file
4. Select SD card
5. Click Flash
6. Wait 10-20 minutes

**Using Win32DiskImager**:
1. Download Win32DiskImager
2. Extract `.img.xz` to `.img` (7-Zip)
3. Open Win32DiskImager
4. Select `.img` file
5. Select SD card drive
6. Click Write

#### Step 3: Boot & Configure
1. Insert SD into Orange Pi
2. Connect Ethernet
3. Power on
4. Find IP (default: 192.168.1.100)
5. SSH: `root@192.168.1.100` (pass: pisonet123)
6. Change password: `passwd`

**Done!** Server is running at `http://192.168.1.100:5000`

---

## 🔧 Customizing the Image

Before creating your master image, customize:

### 1. Change Default Password
```bash
passwd
# Set to something secure
```

### 2. Set Your Preferred IP
```bash
nano /etc/network/interfaces.d/eth0
# Edit: address, gateway, netmask

systemctl restart networking
```

### 3. Add Your Branding
```bash
# Edit motd (message of the day)
nano /etc/update-motd.d/99-custom

# Example:
echo "Welcome to MYINTERNET PISONET Server"
echo "Support: 0912-345-6789"
```

### 4. Configure Coin Values
```bash
nano /opt/pisonet/pisonet_server.py
# Edit COINS_TO_MINUTES dictionary

systemctl restart pisonet
```

### 5. Add WiFi (Optional)
```bash
# For Orange Pi One with USB WiFi
nano /etc/wpa_supplicant/wpa_supplicant.conf

network={
    ssid="YourWiFi"
    psk="YourPassword"
}
```

---

## 📊 Comparison: Image vs Script

| Feature | Pre-Built Image | Auto Script |
|---------|----------------|-------------|
| **Setup Time** | 15 min | 10 min |
| **Download Size** | 2-3 GB | 5 KB |
| **Internet Required** | No | Yes |
| **Skill Level** | Beginner | Intermediate |
| **Customizable** | After flash | During setup |
| **Bulk Deploy** | ✅ Easy | ⚠️ Per-device |
| **Updates** | Reflash | Update script |
| **Best For** | Many locations | Single/few setups |

---

## 🚀 Recommended Workflow

### For Commercial Deployment (10+ Locations)

1. **Create Golden Image** (One time)
   ```
   Armbian → Setup → Customize → Test →
   Build Image → Distribute
   ```

2. **Deploy to Locations**
   - Mail SD cards, or
   - Send download link, or
   - Remote desktop to flash

3. **On-Site Setup** (5 min per location)
   - Insert SD
   - Connect cables
   - Power on
   - Change password
   - Done!

### For Personal Use (1-3 Locations)

1. **Use Automated Script**
   ```
   Armbian → Run Script → Done
   ```

2. **No image building needed**

---

## 📁 File Structure

```
pisonet-server/
├── Client/
│   └── dist/
│       └── index.html          # Deploy to Windows PCs
│
├── Server/
│   ├── orange_pi_autosetup.sh  # Auto-setup script
│   └── build-pisonet-image.sh  # Image builder
│
├── Documentation/
│   ├── QUICK_FLASH_GUIDE.md    # For image users
│   ├── IMAGE_BUILD_COMPLETE_GUIDE.md  # This file
│   ├── ORANGE_PI_IMAGE_CREATION.md
│   └── INSTALLATION_GUIDE.md
│
└── Output/
    └── pisonet-server-v1.0.img.xz  # Distribute this!
```

---

## ⚠️ Important Notes

### Security
- **ALWAYS** change default password before deployment
- **NEVER** distribute image with your actual WiFi credentials
- **CONSIDER** changing default SSH port (22)

### Legal
- Armbian is open source (GPL)
- Your customizations are your property
- Comply with local coin-operated business laws

### Maintenance
- Keep original SD card as master
- Backup data: `/opt/pisonet/backup.sh`
- Update regularly: `apt-get update && apt-get upgrade`

---

## 🎁 Bonus: Cloud Image Building

If you don't have Linux, use cloud:

### Using GitHub Actions (Free)

Create `.github/workflows/build-image.yml`:

```yaml
name: Build PISONET Image
on: [workflow_dispatch]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Install dependencies
        run: sudo apt-get install -y qemu-utils
      
      - name: Build image
        run: |
          # Download Armbian
          wget <armbian-url>
          # Customize image
          # Upload to releases
      
      - name: Upload
        uses: actions/upload-artifact@v2
        with:
          name: pisonet-image
          path: pisonet-server-*.img.xz
```

### Using Docker

```dockerfile
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y \
    qemu-utils \
    parted \
    e2fsprogs \
    xz-utils
COPY build-pisonet-image.sh /
ENTRYPOINT ["/build-pisonet-image.sh"]
```

---

## ✅ Checklist: Before Distributing Image

- [ ] Server starts automatically on boot
- [ ] API responds on port 5000
- [ ] GPIO pins configured correctly
- [ ] Static IP set (or DHCP working)
- [ ] Firewall enabled (port 5000 open)
- [ ] Default password changed to secure value
- [ ] Timezone correct
- [ ] NTP configured
- [ ] Logs rotate properly
- [ ] Tested with actual client PC
- [ ] Tested coin slot and relay
- [ ] Documentation included
- [ ] Checksum generated

---

## 🆘 Support

If you need help:

1. **Image Building Issues**
   - Check `build-pisonet-image.sh` output
   - Verify SD card integrity
   - Ensure enough disk space

2. **Flashing Issues**
   - Try different SD card (brand matters!)
   - Verify checksum
   - Use USB 2.0 port (not 3.0)

3. **Boot Issues**
   - Check power supply (5V/2A minimum)
   - Verify Ethernet connection
   - Check serial console for errors

---

## 🎉 You're Ready!

Choose your path:
- **Quick**: Use `orange_pi_autosetup.sh`
- **Distribute**: Use `build-pisonet-image.sh`
- **Deploy**: Follow `QUICK_FLASH_GUIDE.md`

Your PISONET server will be running in minutes! 🚀