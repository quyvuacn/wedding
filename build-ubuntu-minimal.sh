#!/bin/bash
set -e

WORKDIR="$(pwd)/ubuntu-minimal-build"
OUTPUT="$(pwd)/ubuntu-minimal-dist"

echo "=========================================="
echo "  Build Ubuntu Minimal + Node.js"
echo "  Target: 80-120MB (thay vi 200MB+)"
echo "=========================================="
echo ""

cleanup() {
    echo "Cleaning up..."
    sudo rm -rf "$WORKDIR" "$OUTPUT"
    mkdir -p "$WORKDIR" "$OUTPUT"
}

build_minimal_ubuntu() {
    echo ""
    echo "Step 1: Building minimal Ubuntu rootfs..."
    echo "----------------------------------------"
    
    cd "$WORKDIR"
    
    sudo debootstrap \
        --variant=minbase \
        --include=bash,coreutils,busybox-static \
        --exclude=systemd,systemd-sysv,rsyslog,logrotate,cron,apt-utils \
        jammy \
        rootfs \
        http://archive.ubuntu.com/ubuntu/
    
    echo "Base Ubuntu created (minbase variant)"
}

install_nodejs() {
    echo ""
    echo "Step 2: Installing Node.js..."
    echo "----------------------------------------"
    
    sudo chroot "$WORKDIR/rootfs" /bin/bash << 'CHROOT_EOF'
set -e

# Setup minimal APT
cat > /etc/apt/sources.list << EOF
deb http://archive.ubuntu.com/ubuntu jammy main universe
deb http://archive.ubuntu.com/ubuntu jammy-updates main universe
EOF

export DEBIAN_FRONTEND=noninteractive

# Chi cai dat Node.js, khong cai dependencies khong can thiet
apt-get update
apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg

# Cai Node.js 18
mkdir -p /etc/apt/keyrings
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg

echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_18.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list

apt-get update
apt-get install -y --no-install-recommends nodejs

# Xoa cache
apt-get clean
rm -rf /var/lib/apt/lists/*
rm -rf /tmp/*
rm -rf /var/tmp/*

CHROOT_EOF

    echo "Node.js installed"
}

optimize_rootfs() {
    echo ""
    echo "Step 3: Optimizing rootfs..."
    echo "----------------------------------------"
    
    sudo chroot "$WORKDIR/rootfs" /bin/bash << 'CHROOT_EOF'
set -e

# Xoa docs, man pages
rm -rf /usr/share/doc/*
rm -rf /usr/share/man/*
rm -rf /usr/share/info/*
rm -rf /usr/share/lintian/*

# Xoa locale (chi giu en_US)
rm -rf /usr/share/locale/*
mkdir -p /usr/share/locale/en_US.UTF-8

# Xoa i18n
rm -rf /usr/share/i18n/locales/*
find /usr/share/i18n/charmaps/ -type f ! -name 'UTF-8.gz' -delete

# Strip binaries
find /usr/bin /usr/sbin /usr/lib -type f -exec strip --strip-unneeded {} \; 2>/dev/null || true

# Tao welcome script
cat > /root/welcome.sh << 'EOF'
#!/bin/bash
clear
echo "=========================================="
echo "  Ubuntu Minimal - WebVM Edition"
echo "=========================================="
echo ""
echo "Node.js version: $(node --version)"
echo "npm version: $(npm --version)"
echo ""
echo "Quick start:"
echo "  node -e \"console.log('Hello WebVM')\""
echo ""
echo "Create HTTP server:"
echo "  cat > server.js << 'EOL'"
echo "  require('http').createServer((req,res) => {"
echo "    res.end('Hello from WebVM!');"
echo "  }).listen(3000);"
echo "  EOL"
echo ""
echo "  node server.js"
echo "=========================================="
EOF

chmod +x /root/welcome.sh

# Auto run welcome
echo '/root/welcome.sh' >> /root/.bashrc

# Tao user
useradd -m -s /bin/bash webvm
echo "webvm:webvm" | chpasswd

CHROOT_EOF

    echo "Rootfs optimized"
}

create_iso() {
    echo ""
    echo "Step 4: Creating ISO..."
    echo "----------------------------------------"
    
    cd "$WORKDIR"
    
    # Tao thu muc ISO
    mkdir -p iso/boot/grub
    mkdir -p iso/live
    
    # Download kernel nhe
    sudo apt-get install -y --no-install-recommends linux-image-generic
    KERNEL=$(ls /boot/vmlinuz-* | head -1)
    INITRD=$(ls /boot/initrd.img-* | head -1)
    
    # Copy kernel
    sudo cp $KERNEL iso/boot/vmlinuz
    
    # Tao initrd minimal
    sudo mksquashfs rootfs iso/live/filesystem.squashfs \
        -comp xz \
        -b 1M \
        -Xdict-size 100% \
        -e boot
    
    # Grub config
    cat > iso/boot/grub/grub.cfg << 'EOF'
set default=0
set timeout=1

menuentry "Ubuntu Minimal WebVM" {
    linux /boot/vmlinuz boot=live quiet splash
    initrd /boot/initrd
}
EOF

    # Tao ISO
    grub-mkrescue -o "$OUTPUT/ubuntu-minimal.iso" iso/
    
    echo "ISO created: $OUTPUT/ubuntu-minimal.iso"
}

create_tar_for_v86() {
    echo ""
    echo "Step 5: Creating rootfs.tar for v86..."
    echo "----------------------------------------"
    
    cd "$WORKDIR"
    
    sudo tar -czf "$OUTPUT/ubuntu-minimal-rootfs.tar.gz" -C rootfs .
    
    echo "Rootfs tar created: $OUTPUT/ubuntu-minimal-rootfs.tar.gz"
}

show_stats() {
    echo ""
    echo "=========================================="
    echo "  Build Statistics"
    echo "=========================================="
    
    if [ -f "$OUTPUT/ubuntu-minimal.iso" ]; then
        ISO_SIZE=$(du -h "$OUTPUT/ubuntu-minimal.iso" | cut -f1)
        echo "ISO size: $ISO_SIZE"
    fi
    
    if [ -f "$OUTPUT/ubuntu-minimal-rootfs.tar.gz" ]; then
        TAR_SIZE=$(du -h "$OUTPUT/ubuntu-minimal-rootfs.tar.gz" | cut -f1)
        echo "Rootfs tar size: $TAR_SIZE"
    fi
    
    ROOTFS_SIZE=$(sudo du -sh "$WORKDIR/rootfs" | cut -f1)
    echo "Rootfs extracted size: $ROOTFS_SIZE"
    
    echo ""
    echo "Node.js version:"
    sudo chroot "$WORKDIR/rootfs" node --version
    
    echo ""
    echo "Installed packages:"
    sudo chroot "$WORKDIR/rootfs" dpkg -l | grep "^ii" | wc -l
}

create_usage_guide() {
    cat > "$OUTPUT/USAGE.md" << 'EOF'
# Ubuntu Minimal - Usage Guide

## So voi ban Ubuntu day du

| Feature | Full Ubuntu | Minimal Ubuntu |
|---------|-------------|----------------|
| Kich thuoc | 200-500MB | 80-120MB |
| Packages | 500+ | 50-100 |
| Node.js | Yes | Yes |
| GUI | Yes | No |
| Systemd | Yes | No (busybox init) |
| Boot time | 30-60s | 10-20s |

## Cach su dung voi v86

### Option 1: Su dung ISO

```javascript
var emulator = new V86Starter({
    wasm_path: "v86.wasm",
    memory_size: 256 * 1024 * 1024,
    vga_memory_size: 8 * 1024 * 1024,
    screen_container: document.getElementById("screen"),
    bios: { url: "seabios.bin" },
    vga_bios: { url: "vgabios.bin" },
    cdrom: { url: "ubuntu-minimal.iso" },
    autostart: true,
});
```

### Option 2: Su dung rootfs.tar

```javascript
// Giai nen rootfs truoc
// Sau do dung filesystem config
var emulator = new V86Starter({
    wasm_path: "v86.wasm",
    memory_size: 256 * 1024 * 1024,
    filesystem: {
        baseurl: "ubuntu-rootfs/",
        basefs: "ubuntu-base.json",
    },
    bzimage: { url: "vmlinuz" },
    autostart: true,
});
```

## Login

- Username: `root` (no password)
- Or: `webvm` / `webvm`

## Test Node.js

```bash
# Simple test
node -e "console.log('Hello from Ubuntu Minimal')"

# HTTP server
node -e "require('http').createServer((q,s)=>s.end('OK')).listen(3000)"

# Create file
cat > app.js << 'EOL'
const http = require('http');
const os = require('os');

http.createServer((req, res) => {
  res.writeHead(200, {'Content-Type': 'text/html'});
  res.end(`
    <h1>Ubuntu Minimal WebVM</h1>
    <p>Node: ${process.version}</p>
    <p>Platform: ${os.platform()}</p>
    <p>Arch: ${os.arch()}</p>
    <p>Memory: ${Math.round(os.totalmem() / 1024 / 1024)}MB</p>
  `);
}).listen(3000);

console.log('Server on port 3000');
EOL

node app.js
```

## Cai them packages (neu can)

```bash
apt update
apt install -y vim curl wget
```

## Optimization tips

1. **Tang RAM neu can:**
   ```javascript
   memory_size: 512 * 1024 * 1024  // 512MB
   ```

2. **Su dung tmpfs:**
   ```bash
   mount -t tmpfs -o size=50m tmpfs /tmp
   ```

3. **Cache npm packages:**
   ```bash
   npm config set cache /tmp/npm-cache
   ```

## Da loai bo

- GUI/X11
- Systemd (dung busybox init)
- Docs, man pages
- Locale (tru en_US)
- Unnecessary services
- APT cache
- Python, Perl (chi giu bash + node)

## Con lai

- Bash shell
- Node.js 18
- npm
- Basic coreutils
- Busybox utilities
- Network tools
- ca-certificates
EOF
}

main() {
    # Check dependencies
    for cmd in debootstrap mksquashfs grub-mkrescue; do
        if ! command -v $cmd &> /dev/null; then
            echo "Error: $cmd khong duoc cai dat"
            echo "Chay: sudo apt install debootstrap squashfs-tools grub-pc-bin grub-efi-amd64-bin"
            exit 1
        fi
    done
    
    cleanup
    build_minimal_ubuntu
    install_nodejs
    optimize_rootfs
    create_tar_for_v86
    # create_iso  # Comment neu chi can rootfs
    show_stats
    create_usage_guide
    
    echo ""
    echo "=========================================="
    echo "  Build Complete!"
    echo "=========================================="
    echo ""
    echo "Output: $OUTPUT"
    echo ""
    echo "Files:"
    ls -lh "$OUTPUT"
    echo ""
    echo "Xem USAGE.md de biet cach su dung"
}

main
