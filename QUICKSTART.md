# Quick Start - WebVM Ubuntu/Alpine with Node.js

## Cach nhanh nhat (Su dung Alpine Linux co san)

### Buoc 1: Clone v86

```bash
git clone https://github.com/copy/v86.git
cd v86
npm install
npm run build
```

### Buoc 2: Download Alpine Linux image

```bash
cd images
wget https://github.com/copy/images/releases/download/alpine/alpine-state.bin
wget https://github.com/copy/images/releases/download/alpine/alpine-rootfs-flat.bin
```

### Buoc 3: Tao file HTML

```bash
cat > webvm.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>WebVM - Alpine + Node.js</title>
    <style>
        body { margin: 0; padding: 20px; background: #1a1a1a; }
        #screen_container { 
            background: #000; 
            display: inline-block; 
            border: 2px solid #333; 
        }
        #serial { 
            background: #000; 
            color: #0f0; 
            padding: 20px; 
            font-family: monospace; 
            margin-top: 20px;
            height: 300px;
            overflow-y: auto;
        }
    </style>
</head>
<body>
    <h1 style="color: #fff;">WebVM - Alpine Linux + Node.js</h1>
    <div id="screen_container">
        <canvas id="screen"></canvas>
    </div>
    <pre id="serial"></pre>
    
    <script src="build/libv86.js"></script>
    <script>
        var emulator = new V86Starter({
            wasm_path: "build/v86.wasm",
            memory_size: 512 * 1024 * 1024,
            vga_memory_size: 8 * 1024 * 1024,
            screen_container: document.getElementById("screen_container"),
            bios: { url: "bios/seabios.bin" },
            vga_bios: { url: "bios/vgabios.bin" },
            
            // Alpine Linux
            bzimage: { url: "images/alpine-kernel.bin" },
            initrd: { url: "images/alpine-initrd.bin" },
            filesystem: {
                baseurl: "images/alpine-rootfs/",
                basefs: "images/alpine-basefs.json",
            },
            
            autostart: true,
        });
        
        var serial = document.getElementById("serial");
        emulator.add_listener("serial0-output-char", function(char) {
            serial.textContent += char;
            serial.scrollTop = serial.scrollHeight;
        });
        
        emulator.add_listener("emulator-ready", function() {
            console.log("VM ready!");
        });
    </script>
</body>
</html>
EOF
```

### Buoc 4: Chay server

```bash
python3 -m http.server 8080
```

Mo browser: http://localhost:8080/webvm.html

## Cach 2: Su dung script tu dong

```bash
# Chay script build
./build-webvm.sh

# Doi build xong, chay server
cd webvm-dist
python3 -m http.server 8080
```

## Cach 3: Demo nhanh (Khong can build)

Mo file `webvm.html` da tao trong workspace nay de xem demo UI va huong dan.

## Sau khi VM boot

1. Doi Alpine boot xong (khoang 30s)
2. Login: `root` (khong can password)
3. Cai dat Node.js (neu chua co):

```bash
apk add nodejs npm
```

4. Test Node.js:

```bash
node -e "console.log('Hello from WebVM!')"
```

5. Tao HTTP server:

```bash
cat > server.js << 'EOL'
const http = require('http');
const server = http.createServer((req, res) => {
  res.writeHead(200, {'Content-Type': 'text/html'});
  res.end('<h1>Hello from Node.js in Browser!</h1>');
});
server.listen(3000);
console.log('Server running on port 3000');
EOL

node server.js
```

## Troubleshooting

### Loi: SharedArrayBuffer not defined

Them headers vao server:

```javascript
// Node.js server
const express = require('express');
const app = express();

app.use((req, res, next) => {
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  next();
});

app.use(express.static('.'));
app.listen(8080);
```

### Loi: v86.wasm not found

Dam bao duong dan dung:

```
v86/
  build/
    v86.wasm
    libv86.js
  bios/
    seabios.bin
    vgabios.bin
  images/
    alpine-*.bin
webvm.html
```

### VM khong boot

1. Check console log
2. Tang RAM: `memory_size: 1024 * 1024 * 1024`
3. Thu image khac

## Toi uu hoa

### Tang performance

```javascript
memory_size: 1024 * 1024 * 1024,  // 1GB
vga_memory_size: 16 * 1024 * 1024,  // 16MB
acpi: true,
```

### Giam kich thuoc tai

- Su dung Alpine thay vi Ubuntu
- Xoa packages khong can thiet
- Compress voi xz

### Enable networking

```javascript
network_relay_url: "wss://relay.widgetry.org/",
```

## So sanh cac phuong an

| Phuong an | Setup time | Kich thuoc | Performance |
|-----------|-----------|-----------|-------------|
| Alpine pre-built | 5 phut | 50MB | Tot |
| Custom Alpine | 30 phut | 30-100MB | Tot |
| Custom Ubuntu | 2 gio | 200-500MB | Trung binh |
| WebVM (CheerpX) | 10 phut | Depends | Rat tot |

## Resources

- v86 Github: https://github.com/copy/v86
- v86 Demo: https://copy.sh/v86/
- Alpine Linux: https://alpinelinux.org/
- Node.js: https://nodejs.org/

## Next Steps

1. Custom Alpine image voi Node.js pre-installed
2. Add persistent storage
3. Enable networking
4. Add file upload/download
5. Multi-tab support
6. Save/restore VM state
