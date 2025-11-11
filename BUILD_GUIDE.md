# Huong dan xay dung Ubuntu/Linux ISO chay tren Web voi Node.js

## Tong quan

Co 3 phuong an chinh de chay Linux tren browser:

1. **v86** - JavaScript x86 emulator (Recommended)
2. **WebVM/CheerpX** - Commercial solution
3. **JSLinux** - Bellard's emulator

## Phuong an 1: v86 - Open Source (RECOMMENDED)

### Buoc 1: Cai dat v86

```bash
# Clone v86
git clone https://github.com/copy/v86.git
cd v86

# Cai dat dependencies
npm install

# Build
npm run build

# File can thiet: build/v86.wasm
```

### Buoc 2: Chon Linux Distribution

#### Option A: Alpine Linux (Nhe nhat - 50MB)

```bash
# Download Alpine Linux pre-built image
wget https://github.com/copy/images/releases/download/alpine/alpine-state.bin
wget https://github.com/copy/images/releases/download/alpine/alpine-rootfs.bin

# Alpine da co Node.js trong repo
```

#### Option B: Buildroot (Custom - 20MB)

```bash
# Clone buildroot
git clone https://github.com/buildroot/buildroot.git
cd buildroot

# Configure
make menuconfig

# Settings:
# - Target Architecture: x86_64
# - System configuration > /dev management: Dynamic using devtmpfs + mdev
# - Target packages > Interpreter languages and scripting > nodejs
# - Filesystem images > tar the root filesystem

# Build
make -j$(nproc)

# Output: output/images/rootfs.tar
```

#### Option C: Ubuntu Minimal (Vua phai - 80-120MB)

```bash
#!/bin/bash
# Chi cai Node.js + basic tools, khong cai het

sudo apt install debootstrap squashfs-tools

mkdir ubuntu-minimal
cd ubuntu-minimal

# Minbase variant - chi package co ban
sudo debootstrap --variant=minbase jammy rootfs

sudo chroot rootfs /bin/bash << 'EOF'
# Cai Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt install -y nodejs

# Xoa cache, docs
apt clean
rm -rf /var/lib/apt/lists/*
rm -rf /usr/share/doc/*
rm -rf /usr/share/man/*
exit
EOF

# Tao tar cho v86
sudo tar -czf ubuntu-minimal.tar.gz -C rootfs .
```

Kich thuoc: 80-120MB (thay vi 200-500MB)

#### Option D: Ubuntu Super Minimal (Sieu nhe - 40-60MB)

```bash
#!/bin/bash

# Cai dat cong cu
sudo apt install debootstrap squashfs-tools genisoimage isolinux syslinux

# Tao thu muc lam viec
mkdir ubuntu-custom
cd ubuntu-custom

# Tao rootfs
sudo debootstrap --arch=amd64 --variant=minbase jammy rootfs http://archive.ubuntu.com/ubuntu/

# Chroot va cai dat packages
sudo chroot rootfs /bin/bash << 'EOF'
# Update
apt update

# Cai dat Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt install -y nodejs

# Cai dat packages can thiet
apt install -y vim nano curl wget git

# Cleanup
apt clean
rm -rf /var/lib/apt/lists/*
exit
EOF

# Tao squashfs
sudo mksquashfs rootfs filesystem.squashfs -comp xz -e boot

# Tao ISO (can them kernel va bootloader)
# Xem script day du ben duoi
```

### Buoc 3: Integrate voi Web

Tao file `webvm-full.html`:

```html
<!DOCTYPE html>
<html>
<head>
    <title>WebVM - Ubuntu with Node.js</title>
</head>
<body>
    <div id="screen_container">
        <canvas id="screen"></canvas>
    </div>
    <div id="terminal"></div>
    
    <script src="v86/build/libv86.js"></script>
    <script>
        var emulator = new V86Starter({
            wasm_path: "v86/build/v86.wasm",
            memory_size: 512 * 1024 * 1024,
            vga_memory_size: 8 * 1024 * 1024,
            
            screen_container: document.getElementById("screen_container"),
            
            bios: {
                url: "v86/bios/seabios.bin",
            },
            vga_bios: {
                url: "v86/bios/vgabios.bin",
            },
            
            // Su dung Alpine Linux
            bzimage: {
                url: "images/alpine-kernel.bin",
            },
            initrd: {
                url: "images/alpine-initrd.bin",
            },
            filesystem: {
                baseurl: "images/alpine-rootfs/",
                basefs: "images/alpine-base.json",
            },
            
            // Hoac su dung ISO
            // cdrom: {
            //     url: "images/ubuntu-nodejs.iso",
            // },
            
            autostart: true,
            
            // Network (optional)
            network_relay_url: "wss://relay.widgetry.org/",
        });
        
        // Su dung terminal
        emulator.add_listener("serial0-output-char", function(char) {
            document.getElementById("terminal").textContent += char;
        });
    </script>
</body>
</html>
```

## Phuong an 2: WebVM (Commercial)

WebVM su dung CheerpX technology:

```html
<!DOCTYPE html>
<html>
<head>
    <script src="https://cxrtnc.leaningtech.com/1.0.0/cx.js"></script>
</head>
<body>
    <div id="console"></div>
    <script>
        (async function() {
            const cx = await CheerpX.create({
                mounts: [
                    { type: "ext2", url: "ubuntu.ext2", path: "/" },
                    { type: "devs", path: "/dev" },
                ]
            });
            
            await cx.run("/bin/bash", ["--login"], {
                env: ["HOME=/home/user", "USER=user"],
                cwd: "/home/user"
            });
        })();
    </script>
</body>
</html>
```

## Phuong an 3: Build Script Hoan chinh

Tao file `build-webvm.sh`:

```bash
#!/bin/bash
set -e

WORKDIR="$(pwd)/webvm-build"
OUTPUT="$(pwd)/webvm-dist"

echo "=== Building WebVM Ubuntu with Node.js ==="

# Cleanup
rm -rf "$WORKDIR" "$OUTPUT"
mkdir -p "$WORKDIR" "$OUTPUT"

cd "$WORKDIR"

# 1. Clone v86
echo "Step 1: Cloning v86..."
git clone --depth 1 https://github.com/copy/v86.git
cd v86
npm install
npm run build
cp build/v86.wasm "$OUTPUT/"
cp build/libv86.js "$OUTPUT/"
cd ..

# 2. Download Alpine Linux
echo "Step 2: Downloading Alpine Linux..."
wget -P "$OUTPUT" https://dl-cdn.alpinelinux.org/alpine/v3.18/releases/x86_64/alpine-virt-3.18.0-x86_64.iso

# 3. Convert ISO to v86 format
echo "Step 3: Converting ISO..."
mkdir alpine-extract
7z x "$OUTPUT/alpine-virt-3.18.0-x86_64.iso" -oalpine-extract

# 4. Customize Alpine
echo "Step 4: Adding Node.js..."
# Mount va custom alpine rootfs
# Cai dat nodejs package

# 5. Create filesystem image
echo "Step 5: Creating filesystem..."
# Use v86 tools to create filesystem

# 6. Copy web files
cp ../webvm-full.html "$OUTPUT/index.html"

echo "=== Build complete! ==="
echo "Files in: $OUTPUT"
echo "To serve: cd $OUTPUT && python3 -m http.server 8080"
```

## So sanh cac phuong an

| Phuong an | Kich thuoc | Do kho | Performance | Node.js | De xuat |
|-----------|-----------|--------|-------------|---------|---------|
| v86 + Alpine | 50MB | Trung binh | Tot | Co | ⭐ Best |
| v86 + Ubuntu Super Minimal | 40-60MB | Kho | Tot | Co | Experimental |
| v86 + Ubuntu Minimal | 80-120MB | Trung binh | Tot | Co | Production |
| v86 + Buildroot | 20MB | Rat kho | Rat tot | Co | Expert |
| WebVM/CheerpX | Depends | De | Tot nhat | Co | Commercial |
| JSLinux | 10MB | De | Trung binh | Kho | Limited |

**De xuat:** Dung Alpine Linux cho hau het truong hop. Chi dung Ubuntu khi bat buoc.

## Cach chay Node.js trong WebVM

Sau khi boot vao Linux:

```bash
# Check Node.js version
node --version

# Chay Node.js code
node -e "console.log('Hello from WebVM')"

# Tao file test
cat > test.js << EOF
const http = require('http');
const server = http.createServer((req, res) => {
    res.end('Hello from Node.js in Browser!');
});
server.listen(3000);
console.log('Server running on port 3000');
EOF

node test.js
```

## Toi uu hoa

1. **Giam kich thuoc image:**
   - Xoa docs, man pages
   - Strip binaries
   - Use busybox thay vi coreutils
   - Compress voi xz/lzma

2. **Tang performance:**
   - Tang RAM allocation
   - Su dung KVM acceleration (neu host support)
   - Enable SharedArrayBuffer

3. **Network:**
   - Su dung WebSocket relay
   - NAT configuration

## Resources

- v86: https://github.com/copy/v86
- Alpine Linux: https://alpinelinux.org/
- Buildroot: https://buildroot.org/
- WebVM: https://webvm.io/
- JSLinux: https://bellard.org/jslinux/

## Demo Live

Xem cac demo co san:
- https://copy.sh/v86/ - v86 demos
- https://webvm.io/ - WebVM official
- https://bellard.org/jslinux/ - JSLinux

## Luu y

1. WebAssembly can HTTPS hoac localhost
2. SharedArrayBuffer can Cross-Origin-Opener-Policy headers
3. File lon can serve voi range requests
4. Browser can nhieu RAM (>2GB recommended)
