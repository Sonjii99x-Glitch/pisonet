# 🖼️ Orange Pi PISONET Server - Image Creation Guide

## 📋 Overview

This guide shows you how to create a **flashable .img file** of the complete PISONET server that can be distributed and flashed using Win32DiskImager or BalenaEtcher.

## 🎯 Two Approaches

### Option 1: Automated Setup Script (Recommended - 10 minutes)
Flash standard Armbian, run one script, done.

### Option 2: Create Golden Image (For Distribution - 45 minutes)
Build once, flash to many Orange Pis.

---

## ✅ OPTION 1: Automated Setup (Easiest)

### Step 1: Flash Standard Armbian

1. **Download Armbian for Orange Pi One**:
   ```
   https://www.armbian.com/orange-pi-one/
   ```

2. **Flash to SD Card** (16GB+ recommended):
   - Use **BalenaEtcher** or **Win32DiskImager**
   - Select downloaded Armbian .img
   - Flash to SD card

3. **Boot Orange Pi**:
   - Insert SD card
   - Connect Ethernet
   - Power on
   - Find IP address (check router or use IP scanner)

### Step 2: Run Automated Setup

```bash
# SSH into Orange Pi (default: root/1234)
ssh root@<orange_pi_ip>

# Download and run the automated installer
curl -fsSL https://raw.githubusercontent.com/yourrepo/pisonet/main/orange_pi_autosetup.sh | bash

# Or if you have the file locally:
wget https://your-server.com/orange_pi_autosetup.sh
chmod +x orange_pi_autosetup.sh
./orange_pi_autosetup.sh
```

### Step 3: Done! 🎉

The script automatically:
- ✅ Updates system
- ✅ Installs Python, Flask, GPIO libraries
- ✅ Sets up PISONET server
- ✅ Configures auto-start
- ✅ Sets static IP
- ✅ Creates systemd service

**Total time: 10-15 minutes**

---

## 🔨 OPTION 2: Create Distributable Image File

### Prerequisites

- Linux PC or VM (Ubuntu recommended)
- 16GB+ SD card
- USB SD card reader
- ~20GB free disk space

### Step 1: Prepare Base System

```bash
# On your Linux PC

# 1. Download Armbian for Orange Pi One
wget https://dl.armbian.com/orangepione/archive/Armbian_23.11.1_Orangepione_bookworm_current_6.1.63.img.xz

# 2. Extract
xz -d Armbian_23.11.1_Orangepione_bookworm_current_6.1.63.img.xz

# 3. Flash to SD card (replace X with your device)
sudo dd if=Armbian_23.11.1_Orangepione_bookworm_current_6.1.63.img of=/dev/sdX bs=4M status=progress
sync
```

### Step 2: Boot and Configure

1. Insert SD into Orange Pi
2. Boot and complete initial setup
3. SSH into Orange Pi
4. Run automated setup (from Option 1)
5. Test everything works

### Step 3: Prepare for Imaging

```bash
# On the Orange Pi (SSH)

# 1. Clean up
sudo apt-get clean
sudo apt-get autoremove -y
rm -rf /tmp/*
rm -rf /var/tmp/*
rm -rf /var/log/*
rm -rf ~/.bash_history
history -c

# 2. Remove SSH host keys (will regenerate on first boot)
sudo rm /etc/ssh/ssh_host_*
sudo touch /etc/ssh/ssh_host_key_regeneration_required

# 3. Reset network configurations to template
sudo cat > /etc/network/interfaces.d/eth0 << 'EOF'
auto eth0
iface eth0 inet dhcp
EOF

# 4. Clear machine ID
sudo truncate -s 0 /etc/machine-id
sudo ln -s /etc/machine-id /var/lib/dbus/machine-id

# 5. Shutdown
sudo shutdown -h now
```

### Step 4: Create Image File

```bash
# On your Linux PC

# 1. Insert the SD card into USB reader
# 2. Find the device
lsblk
# Should show something like /dev/sdX (16GB)

# 3. Create compressed image
# (Only copy actual used space, not entire SD)

# First, check partition sizes
sudo fdisk -l /dev/sdX

# Create image of just the used space
# For 16GB card with ~4GB used:
sudo dd if=/dev/sdX of=pisonet-server-v1.0.img bs=4M count=4000 status=progress

# Or copy entire card (safer but larger):
sudo dd if=/dev/sdX of=pisonet-server-v1.0.img bs=4M status=progress

# 4. Compress the image (reduces size significantly)
gzip -c pisonet-server-v1.0.img > pisonet-server-v1.0.img.gz

# Or use xz for better compression:
xz -v -T0 pisonet-server-v1.0.img

# 5. Verify image
ls -lh pisonet-server-v1.0.img*
```

### Step 5: Optimize Image Size

```bash
# Alternative: Shrink image before distribution

# Install required tools
sudo apt-get install gparted

# 1. Loop mount the image
sudo losetup -fP pisonet-server-v1.0.img
sudo losetup -l

# 2. Shrink filesystem (use gparted GUI or command line)
# Use gparted to resize partition to minimum
sudo gparted /dev/loop0

# 3. Truncate image to new size
# Check new partition end
sudo fdisk -l /dev/loop0

# Calculate bytes to keep (partition end + buffer)
# Then truncate
sudo truncate -s $((end_sector * 512)) pisonet-server-v1.0.img

# 4. Detach loop
sudo losetup -d /dev/loop0

# 5. Compress
xz -v -T0 pisonet-server-v1.0.img
```

### Step 6: Test Image

```bash
# Flash image to new SD card
sudo dd if=pisonet-server-v1.0.img of=/dev/sdY bs=4M status=progress

# Boot in Orange Pi
# Should auto-expand filesystem on first boot
# Test all PISONET functions
```

---

## 📤 Distribution

### File Structure for Release

```
pisonet-server-v1.0/
├── pisonet-server-v1.0.img.xz    # Compressed image (~2-3GB)
├── flash-instructions.md         # Quick flash guide
├── first-boot.md                 # First boot configuration
├── default-credentials.txt       # Default login info
└── checksums.sha256              # Verify integrity
```

### Flash Instructions (for end users)

```markdown
# PISONET Server - Flash Instructions

## Requirements
- 16GB or larger microSD card (Class 10 recommended)
- SD card reader
- Win32DiskImager or BalenaEtcher

## Steps

### Windows (Win32DiskImager)
1. Download and extract pisonet-server-v1.0.img.xz
2. Insert SD card
3. Open Win32DiskImager
4. Select image file (.img)
5. Select SD card drive
6. Click "Write"
7. Wait for completion

### Any OS (BalenaEtcher)
1. Download BalenaEtcher from etcher.io
2. Select pisonet-server-v1.0.img.xz (no need to extract!)
3. Select SD card
4. Click Flash

## First Boot
1. Insert SD into Orange Pi
2. Connect Ethernet cable
3. Power on
4. Find IP in router (hostname: pisonet-server)
5. SSH: root@<ip> (password: pisonet123)

## Default Settings
- IP: DHCP (set static in your router or edit /etc/network/interfaces)
- API: http://<ip>:5000
- Admin: Available via client F10

## Change Password Immediately!
ssh root@<ip>
passwd
```

---

## 🔧 Advanced: Automated Image Builder Script

### For CI/CD or Bulk Creation

Create `build-image.sh`:

```bash
#!/bin/bash
set -e

VERSION="1.0.0"
BASE_IMAGE="Armbian_23.11.1_Orangepione_bookworm_current_6.1.63.img"
OUTPUT_NAME="pisonet-server-${VERSION}.img"

# Download base image if not exists
if [ ! -f "$BASE_IMAGE" ]; then
    wget "https://dl.armbian.com/orangepione/archive/${BASE_IMAGE}.xz"
    xz -d "${BASE_IMAGE}.xz"
fi

# Create working copy
cp "$BASE_IMAGE" "$OUTPUT_NAME"

# Mount and customize
LOOP_DEV=$(sudo losetup -fP --show "$OUTPUT_NAME")
MOUNT_DIR=$(mktemp -d)
sudo mount "${LOOP_DEV}p2" "$MOUNT_DIR"
sudo mount "${LOOP_DEV}p1" "${MOUNT_DIR}/boot"

# Copy PISONET server files
sudo mkdir -p "${MOUNT_DIR}/opt/pisonet"
sudo cp -r server/* "${MOUNT_DIR}/opt/pisonet/"

# Install packages in chroot
sudo chroot "$MOUNT_DIR" << 'CHROOT_EOF'
apt-get update
apt-get install -y python3-pip python3-venv libgpiod-dev
# ... more setup
CHROOT_EOF

# Cleanup
sudo umount -R "$MOUNT_DIR"
sudo losetup -d "$LOOP_DEV"
rmdir "$MOUNT_DIR"

# Compress
xz -v -T0 "$OUTPUT_NAME"

echo "✅ Created: ${OUTPUT_NAME}.xz"
```

---

## 🎯 Recommended Approach

For most users, **Option 1 (Automated Setup)** is best because:
- ✅ No Linux PC required
- ✅ Always gets latest updates
- ✅ Smaller download (~5KB script vs 2GB image)
- ✅ Faster (10 min vs 45 min)
- ✅ Customizable

**Use Option 2 (Golden Image)** if:
- You need to deploy to 10+ locations
- End users are non-technical
- You want plug-and-play experience
- You have slow/intermittent internet at deployment sites

---

## 📊 Size Comparison

| Method | Download | Setup Time | Skill Level |
|--------|----------|------------|-------------|
| Auto Script | 5 KB | 10 min | Beginner |
| Raw Image | 16 GB | 20 min | Intermediate |
| Compressed Image | 2-3 GB | 20 min | Intermediate |
| Shrunk Image | 1-2 GB | 20 min | Advanced |

---

## ✅ Quick Start (Choose One)

### A) I want the automated script (EASIEST)
→ Use `orange_pi_autosetup.sh` (created for you)

### B) I want to build a distributable image
→ Follow Option 2 above

### C) I want you to create the image for me
→ I cannot create binary images, but I can:
  1. Provide the complete automated script
  2. Give you exact step-by-step commands
  3. Create a Dockerfile for cloud building
  4. Provide a VirtualBox VM with build tools

---

## 🆘 Need Help?

If you get stuck:
1. Check `INSTALLATION_GUIDE.md`
2. Review `TROUBLESHOOTING.md`
3. Test with `API_TESTING.md`

**Next step**: Check `orange_pi_autosetup.sh` for the automated approach!