#!/bin/bash
################################################################################
# PISONET Server - Image Builder Script
# Creates distributable .img file from configured Orange Pi
# Run this on a Linux PC (Ubuntu recommended)
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
VERSION="1.0.0"
OUTPUT_DIR="./pisonet-images"
OUTPUT_NAME="pisonet-server-v${VERSION}"

# Functions
print_header() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║     🖼️  PISONET Server Image Builder                       ║"
    echo "║     Creates flashable .img for distribution                ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_requirements() {
    echo -e "${BLUE}📋 Checking requirements...${NC}"
    
    if [ "$EUID" -ne 0 ]; then 
        echo -e "${RED}❌ Please run as root (sudo ./build-pisonet-image.sh)${NC}"
        exit 1
    fi
    
    # Check required tools
    local tools="dd fdisk losetup parted resize2fs e2fsck xz"
    for tool in $tools; do
        if ! command -v $tool &> /dev/null; then
            echo -e "${YELLOW}⚠️  $tool not found. Installing...${NC}"
            apt-get update
            apt-get install -y coreutils fdisk mount parted e2fsprogs xz-utils
            break
        fi
    done
    
    echo -e "${GREEN}✅ Requirements met${NC}"
}

detect_sd_card() {
    echo ""
    echo -e "${BLUE}💾 Detecting SD card...${NC}"
    echo "─────────────────────────────────────────────────────────────"
    
    echo "Available block devices:"
    lsblk -d -o NAME,SIZE,MODEL,VENDOR | grep -E "^NAME|sd|mmc"
    
    echo ""
    echo -e "${YELLOW}⚠️  WARNING: This will read the entire SD card!${NC}"
    echo "   Make sure you select the correct device."
    echo ""
    read -p "Enter SD card device (e.g., sdb, mmcblk0): " SD_DEVICE
    
    SD_PATH="/dev/${SD_DEVICE}"
    
    if [ ! -b "$SD_PATH" ]; then
        echo -e "${RED}❌ Device $SD_PATH not found!${NC}"
        exit 1
    fi
    
    # Show device info
    echo ""
    echo "Device info:"
    fdisk -l "$SD_PATH" | head -10
    
    echo ""
    read -p "Is this correct? (yes/no): " CONFIRM
    if [ "$CONFIRM" != "yes" ]; then
        echo "Aborted."
        exit 0
    fi
}

calculate_used_space() {
    echo ""
    echo -e "${BLUE}📊 Analyzing partition usage...${NC}"
    
    # Get partition info
    PART_INFO=$(fdisk -l "$SD_PATH" 2>/dev/null)
    
    # Find last used sector
    LAST_SECTOR=$(echo "$PART_INFO" | grep -E "^${SD_PATH}p?[0-9]" | tail -1 | awk '{print $3}')
    
    # Add margin (100MB)
    MARGIN_SECTORS=$((100 * 1024 * 1024 / 512))
    END_SECTOR=$((LAST_SECTOR + MARGIN_SECTORS))
    
    # Calculate bytes
    IMAGE_SIZE_BYTES=$((END_SECTOR * 512))
    IMAGE_SIZE_MB=$((IMAGE_SIZE_BYTES / 1024 / 1024))
    IMAGE_SIZE_GB=$(echo "scale=2; $IMAGE_SIZE_MB / 1024" | bc)
    
    echo "   Last used sector: $LAST_SECTOR"
    echo "   Image size: $IMAGE_SIZE_MB MB ($IMAGE_SIZE_GB GB)"
    echo ""
    read -p "Continue with this size? (yes/no): " CONFIRM
    if [ "$CONFIRM" != "yes" ]; then
        echo "Aborted."
        exit 0
    fi
    
    echo "$IMAGE_SIZE_BYTES"
}

create_raw_image() {
    local image_size=$1
    
    echo ""
    echo -e "${BLUE}💿 Creating raw image...${NC}"
    echo "─────────────────────────────────────────────────────────────"
    
    mkdir -p "$OUTPUT_DIR"
    local output_file="${OUTPUT_DIR}/${OUTPUT_NAME}.img"
    
    echo "This will take several minutes..."
    echo "Reading $SD_PATH to $output_file"
    echo "Size: $(($image_size / 1024 / 1024)) MB"
    echo ""
    
    # Create image with progress
    dd if="$SD_PATH" of="$output_file" bs=4M count=$(($image_size / 4194304)) status=progress conv=fsync
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Raw image created: $output_file${NC}"
        ls -lh "$output_file"
    else
        echo -e "${RED}❌ Failed to create image${NC}"
        exit 1
    fi
}

shrink_image() {
    echo ""
    echo -e "${BLUE}🔧 Shrinking image...${NC}"
    echo "─────────────────────────────────────────────────────────────"
    
    local image_file="${OUTPUT_DIR}/${OUTPUT_NAME}.img"
    
    # Setup loop device
    LOOP_DEV=$(losetup -fP --show "$image_file")
    echo "Using loop device: $LOOP_DEV"
    
    # Check filesystem
    echo "Checking filesystem..."
    e2fsck -f "${LOOP_DEV}p2" -y || true
    
    # Resize filesystem to minimum
    echo "Resizing filesystem..."
    resize2fs -M "${LOOP_DEV}p2"
    
    # Get new size
    BLOCK_COUNT=$(dumpe2fs -h "${LOOP_DEV}p2" 2>/dev/null | grep "Block count:" | awk '{print $3}')
    BLOCK_SIZE=$(dumpe2fs -h "${LOOP_DEV}p2" 2>/dev/null | grep "Block size:" | awk '{print $3}')
    FS_SIZE_BYTES=$((BLOCK_COUNT * BLOCK_SIZE))
    
    echo "   Filesystem size: $(($FS_SIZE_BYTES / 1024 / 1024)) MB"
    
    # Calculate partition end
    START_SECTOR=$(fdisk -l "$LOOP_DEV" 2>/dev/null | grep "${LOOP_DEV}p2" | awk '{print $2}')
    SECTORS=$(( (FS_SIZE_BYTES + 511) / 512 ))
    END_SECTOR=$((START_SECTOR + SECTORS + 1000))  # Add margin
    
    echo "   New end sector: $END_SECTOR"
    
    # Resize partition
    echo "Resizing partition..."
    parted ---pretend-input-tty "$LOOP_DEV" << PARTED_CMDS
resizepart 2
${END_SECTOR}s
yes
quit
PARTED_CMDS
    
    # Detach loop
    losetup -d "$LOOP_DEV"
    
    # Truncate image
    IMAGE_SIZE_BYTES=$((END_SECTOR * 512 + 1024 * 1024))  # Add 1MB buffer
    echo "Truncating image to $(($IMAGE_SIZE_BYTES / 1024 / 1024)) MB..."
    truncate -s "$IMAGE_SIZE_BYTES" "$image_file"
    
    echo -e "${GREEN}✅ Image optimized${NC}"
    ls -lh "$image_file"
}

compress_image() {
    echo ""
    echo -e "${BLUE}🗜️  Compressing image...${NC}"
    echo "─────────────────────────────────────────────────────────────"
    
    local input_file="${OUTPUT_DIR}/${OUTPUT_NAME}.img"
    local output_file="${OUTPUT_DIR}/${OUTPUT_NAME}.img.xz"
    
    echo "This may take 10-20 minutes..."
    echo "Input:  $input_file ($(du -h "$input_file" | cut -f1))"
    echo "Output: $output_file"
    echo ""
    
    # Compress with xz (multi-threaded)
    xz -v -T0 -k "$input_file"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Compressed successfully!${NC}"
        echo ""
        echo "File sizes:"
        ls -lh "${OUTPUT_DIR}/${OUTPUT_NAME}.img"*
        
        # Calculate compression ratio
        ORIG_SIZE=$(stat -f%z "$input_file" 2>/dev/null || stat -c%s "$input_file")
        COMP_SIZE=$(stat -f%z "$output_file" 2>/dev/null || stat -c%s "$output_file")
        RATIO=$(echo "scale=1; ($ORIG_SIZE - $COMP_SIZE) * 100 / $ORIG_SIZE" | bc)
        
        echo ""
        echo "Compression ratio: ${RATIO}%"
    else
        echo -e "${RED}❌ Compression failed${NC}"
    fi
}

create_checksum() {
    echo ""
    echo -e "${BLUE}🔐 Creating checksums...${NC}"
    
    cd "$OUTPUT_DIR"
    
    sha256sum "${OUTPUT_NAME}.img" > "${OUTPUT_NAME}.img.sha256"
    sha256sum "${OUTPUT_NAME}.img.xz" > "${OUTPUT_NAME}.img.xz.sha256"
    
    echo -e "${GREEN}✅ Checksums created${NC}"
    cat "${OUTPUT_NAME}.img.xz.sha256"
}

create_readme() {
    echo ""
    echo -e "${BLUE}📝 Creating README...${NC}"
    
    cat > "${OUTPUT_DIR}/README.txt" << EOF
PISONET Server v${VERSION}
═══════════════════════════════════════════════════════════════

📋 CONTENTS:
  - ${OUTPUT_NAME}.img.xz    : Compressed disk image (flash this!)
  - ${OUTPUT_NAME}.img       : Raw disk image (alternative)
  - *.sha256                 : Checksum files (verify integrity)

💻 REQUIREMENTS:
  - Orange Pi One (1GB RAM)
  - 16GB or larger microSD card (Class 10 recommended)
  - SD card reader
  - Win32DiskImager or BalenaEtcher

🔧 FLASHING INSTRUCTIONS:

  Windows (Win32DiskImager):
  1. Extract ${OUTPUT_NAME}.img.xz (use 7-Zip)
  2. Insert SD card
  3. Open Win32DiskImager
  4. Select extracted .img file
  5. Select SD card drive
  6. Click Write
  7. Wait for completion (10-20 min)

  Any OS (BalenaEtcher - RECOMMENDED):
  1. Download BalenaEtcher from etcher.io
  2. Select ${OUTPUT_NAME}.img.xz (no need to extract!)
  3. Select SD card
  4. Click Flash

🚀 FIRST BOOT:
  1. Insert SD into Orange Pi One
  2. Connect Ethernet cable
  3. Power on
  4. Find IP in router (hostname: pisonet-server)
     Or use default: 192.168.1.100
  5. SSH into the Pi:
     ssh root@192.168.1.100
     Password: pisonet123

⚙️  DEFAULT CONFIGURATION:
  - Static IP: 192.168.1.100
  - Gateway: 192.168.1.1
  - API Port: 5000
  - Change password immediately: passwd

🌐 CLIENT CONFIGURATION:
  In your PISONET client app, set server to:
  http://192.168.1.100:5000

🛠️  TROUBLESHOOTING:
  - View server status:  /opt/pisonet/status.sh
  - View logs:           /opt/pisonet/logs.sh
  - Restart server:      systemctl restart pisonet
  - Check service:       systemctl status pisonet

📞 SUPPORT:
  - Check documentation in docs/ folder
  - Visit: https://github.com/yourrepo/pisonet

═══════════════════════════════════════════════════════════════
Generated: $(date)
Version: ${VERSION}
EOF
    
    echo -e "${GREEN}✅ README created${NC}"
}

verify_image() {
    echo ""
    echo -e "${BLUE}✅ Verifying image...${NC}"
    echo "─────────────────────────────────────────────────────────────"
    
    local image_file="${OUTPUT_DIR}/${OUTPUT_NAME}.img"
    
    # Check file integrity
    echo "Checking filesystem..."
    LOOP_DEV=$(losetup -fP --show "$image_file")
    
    # Check boot partition
    if [ -b "${LOOP_DEV}p1" ]; then
        echo "   Boot partition: OK"
        fsck.vfat -n "${LOOP_DEV}p1" 2>/dev/null && echo "   Boot fs: OK" || echo "   Boot fs: WARNING"
    fi
    
    # Check root partition
    if [ -b "${LOOP_DEV}p2" ]; then
        echo "   Root partition: OK"
        e2fsck -n "${LOOP_DEV}p2" 2>/dev/null && echo "   Root fs: OK" || echo "   Root fs: WARNING"
    fi
    
    losetup -d "$LOOP_DEV"
    
    echo -e "${GREEN}✅ Image verification complete${NC}"
}

cleanup() {
    echo ""
    echo -e "${BLUE}🧹 Cleaning up...${NC}"
    
    # Remove uncompressed image if compressed exists
    if [ -f "${OUTPUT_DIR}/${OUTPUT_NAME}.img.xz" ]; then
        echo "   Keeping compressed image only"
        rm -f "${OUTPUT_DIR}/${OUTPUT_NAME}.img"
    fi
    
    echo -e "${GREEN}✅ Cleanup complete${NC}"
}

main() {
    print_header
    check_requirements
    detect_sd_card
    
    local image_size=$(calculate_used_space)
    create_raw_image "$image_size"
    
    read -p "Shrink image to minimum size? (recommended) (yes/no): " SHRINK
    if [ "$SHRINK" = "yes" ]; then
        shrink_image
    fi
    
    read -p "Compress image with xz? (recommended) (yes/no): " COMPRESS
    if [ "$COMPRESS" = "yes" ]; then
        compress_image
    fi
    
    create_checksum
    create_readme
    verify_image
    cleanup
    
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
    echo "                    🎉 IMAGE BUILD COMPLETE! 🎉"
    echo "═══════════════════════════════════════════════════════════════"
    echo ""
    echo -e "${GREEN}📁 Output files in: ${OUTPUT_DIR}/${NC}"
    echo ""
    ls -lh "${OUTPUT_DIR}"
    echo ""
    echo -e "${YELLOW}⚠️  NEXT STEPS:${NC}"
    echo "   1. Copy ${OUTPUT_NAME}.img.xz to your distribution folder"
    echo "   2. Test by flashing to a new SD card"
    echo "   3. Boot in Orange Pi and verify functionality"
    echo "   4. Distribute to your PISONET locations!"
    echo ""
    echo "═══════════════════════════════════════════════════════════════"
}

# Handle Ctrl+C
trap 'echo -e "\n${RED}❌ Aborted${NC}"; exit 1' INT

# Run main
main
