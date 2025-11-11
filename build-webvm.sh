#!/bin/bash
set -e

WORKDIR="$(pwd)/webvm-build"
OUTPUT="$(pwd)/webvm-dist"

echo "=========================================="
echo "  WebVM Builder - Ubuntu + Node.js"
echo "=========================================="
echo ""

cleanup() {
    echo "Cleaning up old builds..."
    rm -rf "$WORKDIR" "$OUTPUT"
    mkdir -p "$WORKDIR" "$OUTPUT"
}

build_v86() {
    echo ""
    echo "Step 1: Building v86 emulator..."
    echo "----------------------------------------"
    
    cd "$WORKDIR"
    
    if [ ! -d "v86" ]; then
        git clone --depth 1 https://github.com/copy/v86.git
    fi
    
    cd v86
    npm install
    npm run build
    
    echo "Copying v86 files..."
    cp build/v86.wasm "$OUTPUT/"
    cp build/libv86.js "$OUTPUT/"
    cp bios/seabios.bin "$OUTPUT/"
    cp bios/vgabios.bin "$OUTPUT/"
    
    echo "v86 build complete!"
}

download_alpine() {
    echo ""
    echo "Step 2: Downloading Alpine Linux..."
    echo "----------------------------------------"
    
    cd "$OUTPUT"
    
    if [ ! -f "alpine-virt.iso" ]; then
        wget -O alpine-virt.iso https://dl-cdn.alpinelinux.org/alpine/v3.18/releases/x86_64/alpine-virt-3.18.0-x86_64.iso
        echo "Alpine Linux downloaded!"
    else
        echo "Alpine Linux already exists, skipping download"
    fi
}

build_custom_alpine() {
    echo ""
    echo "Step 3: Building custom Alpine with Node.js..."
    echo "----------------------------------------"
    
    cd "$WORKDIR"
    
    cat > Dockerfile.alpine << 'EOF'
FROM alpine:3.18

RUN apk add --no-cache \
    nodejs \
    npm \
    bash \
    curl \
    wget \
    git \
    vim \
    nano \
    htop

RUN npm install -g http-server nodemon pm2

RUN adduser -D -s /bin/bash user && \
    echo "user:user" | chpasswd

WORKDIR /home/user

RUN cat > /home/user/welcome.txt << 'WELCOME'
================================================
  Welcome to WebVM - Alpine Linux + Node.js
================================================

Node.js version: $(node --version)
NPM version: $(npm --version)

Quick start:
  node --version
  npm --version
  
Create a simple HTTP server:
  cat > server.js << 'EOL'
  const http = require('http');
  const server = http.createServer((req, res) => {
    res.writeHead(200, {'Content-Type': 'text/plain'});
    res.end('Hello from WebVM Node.js!');
  });
  server.listen(3000, () => {
    console.log('Server running on port 3000');
  });
  EOL
  
  node server.js

Have fun!
================================================
WELCOME

RUN chown -R user:user /home/user

CMD ["/bin/bash"]
EOF

    echo "Building custom Alpine image..."
    docker build -f Dockerfile.alpine -t webvm-alpine .
    
    echo "Exporting rootfs..."
    docker create --name webvm-temp webvm-alpine
    docker export webvm-temp > alpine-custom.tar
    docker rm webvm-temp
    
    mkdir -p alpine-rootfs
    tar -xf alpine-custom.tar -C alpine-rootfs
    
    echo "Custom Alpine built!"
}

create_buildroot_config() {
    echo ""
    echo "Step 4: Creating Buildroot configuration..."
    echo "----------------------------------------"
    
    cd "$WORKDIR"
    
    cat > buildroot-config.txt << 'EOF'
# Buildroot Configuration for WebVM

# Architecture
BR2_x86_64=y

# Toolchain
BR2_TOOLCHAIN_BUILDROOT_GLIBC=y

# System
BR2_TARGET_GENERIC_HOSTNAME="webvm"
BR2_TARGET_GENERIC_ISSUE="Welcome to WebVM"
BR2_ROOTFS_DEVICE_CREATION_DYNAMIC_MDEV=y

# Kernel
BR2_LINUX_KERNEL=y
BR2_LINUX_KERNEL_CUSTOM_VERSION=y
BR2_LINUX_KERNEL_CUSTOM_VERSION_VALUE="5.15.0"

# Packages
BR2_PACKAGE_BUSYBOX=y
BR2_PACKAGE_NODEJS=y
BR2_PACKAGE_VIM=y
BR2_PACKAGE_NANO=y
BR2_PACKAGE_CURL=y
BR2_PACKAGE_WGET=y

# Filesystem
BR2_TARGET_ROOTFS_TAR=y
BR2_TARGET_ROOTFS_SQUASHFS=y
EOF

    echo "Buildroot config created at: buildroot-config.txt"
    echo "To use: make menuconfig in buildroot directory"
}

create_web_interface() {
    echo ""
    echo "Step 5: Creating web interface..."
    echo "----------------------------------------"
    
    cat > "$OUTPUT/index.html" << 'EOF'
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>WebVM - Ubuntu/Alpine with Node.js</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Consolas', 'Monaco', monospace;
            background: #0a0e27;
            color: #fff;
            height: 100vh;
            display: flex;
            flex-direction: column;
        }
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
            text-align: center;
        }
        .header h1 { font-size: 28px; margin-bottom: 5px; }
        .header p { opacity: 0.9; }
        .container {
            flex: 1;
            display: flex;
            overflow: hidden;
        }
        .sidebar {
            width: 300px;
            background: #1a1e3a;
            padding: 20px;
            overflow-y: auto;
            border-right: 1px solid #2a2e4a;
        }
        .sidebar h3 { margin-bottom: 15px; color: #667eea; }
        .control { margin-bottom: 15px; }
        .control label {
            display: block;
            margin-bottom: 5px;
            color: #a0a0a0;
        }
        .control select, .control button {
            width: 100%;
            padding: 10px;
            border: 1px solid #2a2e4a;
            background: #0a0e27;
            color: #fff;
            border-radius: 5px;
            cursor: pointer;
        }
        .control button {
            background: #667eea;
            font-weight: bold;
            transition: all 0.3s;
        }
        .control button:hover { background: #5568d3; }
        .control button:disabled {
            background: #333;
            cursor: not-allowed;
        }
        .main-area {
            flex: 1;
            display: flex;
            flex-direction: column;
        }
        .tabs {
            background: #1a1e3a;
            display: flex;
            padding: 0 20px;
            gap: 10px;
        }
        .tab {
            padding: 15px 25px;
            background: none;
            border: none;
            color: #a0a0a0;
            cursor: pointer;
            border-bottom: 2px solid transparent;
            transition: all 0.3s;
        }
        .tab.active {
            color: #667eea;
            border-bottom-color: #667eea;
        }
        .tab-content { display: none; flex: 1; }
        .tab-content.active { display: flex; flex-direction: column; }
        #screen-container {
            flex: 1;
            background: #000;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        #screen { border: 1px solid #2a2e4a; }
        #serial {
            flex: 1;
            background: #0a0e27;
            color: #0f0;
            padding: 20px;
            overflow-y: auto;
            font-family: 'Courier New', monospace;
        }
        .info-box {
            background: #1a1e3a;
            border-left: 3px solid #667eea;
            padding: 15px;
            margin-top: 15px;
        }
        .status {
            display: inline-block;
            width: 10px;
            height: 10px;
            border-radius: 50%;
            background: #4ade80;
            animation: pulse 2s infinite;
        }
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>WebVM - Linux in Browser</h1>
        <p>Chay Alpine Linux + Node.js truc tiep trong trinh duyet</p>
    </div>
    
    <div class="container">
        <div class="sidebar">
            <h3>Cau hinh VM</h3>
            
            <div class="control">
                <label>RAM:</label>
                <select id="ram">
                    <option value="128">128 MB</option>
                    <option value="256" selected>256 MB</option>
                    <option value="512">512 MB</option>
                </select>
            </div>
            
            <div class="control">
                <label>VGA RAM:</label>
                <select id="vga-ram">
                    <option value="2">2 MB</option>
                    <option value="8" selected>8 MB</option>
                </select>
            </div>
            
            <div class="control">
                <button id="start-btn" onclick="startVM()">Khoi dong VM</button>
            </div>
            
            <div class="control">
                <button onclick="resetVM()">Reset VM</button>
            </div>
            
            <div class="control">
                <button onclick="saveState()">Luu trang thai</button>
            </div>
            
            <div class="info-box">
                <h4 style="margin-bottom: 10px;">Trang thai:</h4>
                <p><span class="status"></span> <span id="status">Chua khoi dong</span></p>
            </div>
            
            <div class="info-box">
                <h4 style="margin-bottom: 10px;">Thong tin:</h4>
                <p style="font-size: 12px; line-height: 1.6;">
                    OS: Alpine Linux<br>
                    Kernel: 5.15<br>
                    Node.js: v18.x<br>
                    Tech: v86 + WASM
                </p>
            </div>
        </div>
        
        <div class="main-area">
            <div class="tabs">
                <button class="tab active" onclick="switchTab('screen')">Man hinh</button>
                <button class="tab" onclick="switchTab('terminal')">Terminal</button>
            </div>
            
            <div id="screen-tab" class="tab-content active">
                <div id="screen-container">
                    <canvas id="screen"></canvas>
                </div>
            </div>
            
            <div id="terminal-tab" class="tab-content">
                <div id="serial"></div>
            </div>
        </div>
    </div>
    
    <script src="libv86.js"></script>
    <script>
        let emulator = null;
        
        function switchTab(tab) {
            document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
            event.target.classList.add('active');
            document.getElementById(tab + '-tab').classList.add('active');
        }
        
        function log(msg) {
            const serial = document.getElementById('serial');
            serial.innerHTML += msg + '\n';
            serial.scrollTop = serial.scrollHeight;
        }
        
        async function startVM() {
            const btn = document.getElementById('start-btn');
            btn.disabled = true;
            btn.textContent = 'Dang khoi dong...';
            
            const ram = parseInt(document.getElementById('ram').value);
            const vgaRam = parseInt(document.getElementById('vga-ram').value);
            
            document.getElementById('status').textContent = 'Dang khoi dong...';
            
            try {
                emulator = new V86Starter({
                    wasm_path: "v86.wasm",
                    memory_size: ram * 1024 * 1024,
                    vga_memory_size: vgaRam * 1024 * 1024,
                    screen_container: document.getElementById("screen-container"),
                    bios: { url: "seabios.bin" },
                    vga_bios: { url: "vgabios.bin" },
                    cdrom: { url: "alpine-virt.iso" },
                    autostart: true,
                });
                
                emulator.add_listener("emulator-ready", function() {
                    log("VM ready!");
                    document.getElementById('status').textContent = 'Dang chay';
                    btn.textContent = 'Da khoi dong';
                });
                
                emulator.add_listener("serial0-output-char", function(char) {
                    log(char);
                });
                
            } catch (error) {
                log("Error: " + error.message);
                log("");
                log("Can cac file sau:");
                log("- v86.wasm");
                log("- libv86.js");
                log("- seabios.bin");
                log("- vgabios.bin");
                log("- alpine-virt.iso");
                log("");
                log("Chay build-webvm.sh de tai cac file nay");
                btn.disabled = false;
                btn.textContent = 'Khoi dong VM';
            }
        }
        
        function resetVM() {
            if (emulator) {
                emulator.stop();
                emulator.destroy();
                emulator = null;
            }
            document.getElementById('serial').innerHTML = '';
            document.getElementById('status').textContent = 'Da dung';
            document.getElementById('start-btn').disabled = false;
            document.getElementById('start-btn').textContent = 'Khoi dong VM';
        }
        
        async function saveState() {
            if (!emulator) return;
            const state = await emulator.save_state();
            const blob = new Blob([state], {type: 'application/octet-stream'});
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = 'webvm-state.bin';
            a.click();
            log("Da luu trang thai VM");
        }
    </script>
</body>
</html>
EOF

    echo "Web interface created!"
}

create_readme() {
    cat > "$OUTPUT/README.md" << 'EOF'
# WebVM - Ubuntu/Alpine Linux with Node.js in Browser

## Quick Start

1. Tai cac file can thiet:
   ```bash
   ./build-webvm.sh
   ```

2. Serve files:
   ```bash
   cd webvm-dist
   python3 -m http.server 8080
   ```

3. Mo browser: http://localhost:8080

## Files Structure

- index.html - Web interface
- v86.wasm - WebAssembly emulator
- libv86.js - v86 library
- seabios.bin - BIOS
- vgabios.bin - VGA BIOS
- alpine-virt.iso - Alpine Linux ISO

## Requirements

- Modern browser (Chrome/Firefox/Edge)
- HTTPS or localhost
- 2GB+ RAM recommended

## Node.js Usage

Sau khi boot vao Alpine:

```bash
# Login (user: root, no password)

# Check Node.js
node --version

# Create test server
cat > server.js << 'EOL'
const http = require('http');
http.createServer((req, res) => {
  res.end('Hello WebVM!');
}).listen(3000);
EOL

node server.js
```

## Custom Build

Xem BUILD_GUIDE.md de tao custom image.

## Tech Stack

- v86: JavaScript x86 emulator
- Alpine Linux: Lightweight distro
- Node.js: JavaScript runtime
- WebAssembly: Native performance

## Resources

- v86: https://github.com/copy/v86
- Alpine: https://alpinelinux.org/
- Node.js: https://nodejs.org/
EOF

    echo "README created!"
}

main() {
    echo "Starting build process..."
    
    cleanup
    build_v86
    download_alpine
    create_buildroot_config
    create_web_interface
    create_readme
    
    echo ""
    echo "=========================================="
    echo "  Build Complete!"
    echo "=========================================="
    echo ""
    echo "Output directory: $OUTPUT"
    echo ""
    echo "To start:"
    echo "  cd $OUTPUT"
    echo "  python3 -m http.server 8080"
    echo ""
    echo "Then open: http://localhost:8080"
    echo ""
}

main
