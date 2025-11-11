# WebVM - Linux tren Browser voi Node.js

## TL;DR - Chon ngay

```bash
# De nhat - Alpine Linux (50MB, ready to use)
wget https://github.com/copy/images/releases/alpine/...
# -> Xem QUICKSTART.md

# Ubuntu Minimal (80-120MB, can build)
./build-ubuntu-minimal.sh
# -> 30-60 phut build time

# Ubuntu Super Minimal (40-60MB, experimental)
./build-ubuntu-super-minimal.sh
# -> 15 phut build time
```

**De xuat: Dung Alpine Linux**, neu khong duoc moi thu Ubuntu.

---

## Files trong project

### Scripts

| File | Muc dich | Thoi gian | Output |
|------|----------|-----------|--------|
| `build-webvm.sh` | Build day du v86 + Alpine | 30 phut | 50MB |
| `build-ubuntu-minimal.sh` | Build Ubuntu nhe | 60 phut | 80-120MB |
| `build-ubuntu-super-minimal.sh` | Build Ubuntu sieu nhe | 15 phut | 40-60MB |

### Documentation

| File | Noi dung |
|------|----------|
| `QUICKSTART.md` | Huong dan nhanh nhat (5 phut) |
| `BUILD_GUIDE.md` | Huong dan chi tiet day du |
| `COMPARISON.md` | So sanh cac phuong an |
| `SUMMARY.md` | File nay - Tong quan |

### Demo

| File | Muc dich |
|------|----------|
| `webvm.html` | Demo UI, khong can build |
| `webvm-package.json` | Package config |

---

## Cach nhanh nhat (5 phut)

### Buoc 1: Xem demo UI

```bash
# Mo file webvm.html trong browser
open webvm.html
# Hoac
firefox webvm.html
```

File nay chua:
- UI demo day du
- Huong dan tich hop
- Code example

### Buoc 2: Chon phuong an

**Nen chon: Alpine Linux**
- Kich thuoc: 50MB
- Setup: 5 phut
- Co san, khong can build

Xem chi tiet trong `QUICKSTART.md`

---

## So sanh nhanh

### Kich thuoc

```
Alpine:          50MB  |██████████|
Ubuntu Super:    60MB  |████████████|
Ubuntu Minimal: 100MB  |████████████████████|
Ubuntu Full:    300MB  |████████████████████████████████████████████████████████████|
```

### Features

| Feature | Alpine | Ubuntu Super | Ubuntu Minimal |
|---------|--------|--------------|----------------|
| Size | 50MB | 60MB | 100MB |
| Node.js | ✓ | ✓ | ✓ |
| Package manager | apk | ✗ | apt |
| Build time | 0 (download) | 15 min | 60 min |
| Difficulty | Easy | Medium | Medium |
| Production ready | ✓ | Experimental | ✓ |

### Performance trong browser

Boot time (RAM 512MB):
- Alpine: 10s
- Ubuntu Super: 15s  
- Ubuntu Minimal: 20s

Memory usage (idle):
- Alpine: 50MB
- Ubuntu Super: 60MB
- Ubuntu Minimal: 80MB

---

## Tech Stack

```
Browser
  └─ WebAssembly (v86.wasm)
      └─ x86 Emulator
          └─ Linux Kernel
              └─ Rootfs
                  ├─ Alpine Linux (50MB) ← DE XUAT
                  ├─ Ubuntu Super (60MB)
                  └─ Ubuntu Minimal (100MB)
```

### Core components

1. **v86** - JavaScript x86 emulator
   - WebAssembly-based
   - Chay trong browser
   - Open source

2. **Alpine Linux** - Lightweight distro
   - Musl libc
   - Package manager: apk
   - 5MB base, 50MB with Node.js

3. **Node.js** - JavaScript runtime
   - Version 18.x
   - Pre-installed
   - Full npm support

---

## Use cases

### 1. Hoc lap trinh
- Alpine Linux
- Boot nhanh, size nho
- Co package manager

### 2. Demo/Prototype
- Alpine Linux
- Setup nhanh
- Ready to use

### 3. Production app
- Ubuntu Minimal
- Stable, APT support
- Team familiar

### 4. Node.js app standalone
- Ubuntu Super Minimal
- Nhe, pure Ubuntu
- No package manager needed

---

## Getting Started

### Option A: Dung Alpine (5 phut)

```bash
# 1. Clone v86
git clone https://github.com/copy/v86.git
cd v86

# 2. Build
npm install && npm run build

# 3. Download Alpine
cd images
wget https://github.com/copy/images/releases/alpine/...

# 4. Serve
cd ..
python3 -m http.server 8080

# 5. Open browser
open http://localhost:8080/examples/alpine.html
```

### Option B: Build Ubuntu Minimal (60 phut)

```bash
# 1. Chay script
./build-ubuntu-minimal.sh

# 2. Serve
cd ubuntu-minimal-dist
python3 -m http.server 8080

# 3. Open browser
open http://localhost:8080
```

### Option C: Build Ubuntu Super (15 phut)

```bash
# 1. Chay script
./build-ubuntu-super-minimal.sh

# 2. Serve
cd ubuntu-super-minimal-dist
python3 -m http.server 8080

# 3. Open browser
open http://localhost:8080
```

---

## Architecture

```
┌─────────────────────────────────────────┐
│           Browser Window                 │
├─────────────────────────────────────────┤
│  HTML + CSS + JavaScript                 │
│                                          │
│  ┌────────────────────────────────────┐ │
│  │      v86.wasm (5MB)                 │ │
│  │  ┌──────────────────────────────┐  │ │
│  │  │   x86 CPU Emulator           │  │ │
│  │  │  ┌────────────────────────┐  │  │ │
│  │  │  │  Linux Kernel          │  │  │ │
│  │  │  │  ┌──────────────────┐  │  │  │ │
│  │  │  │  │   Alpine Linux   │  │  │  │ │
│  │  │  │  │   - Node.js      │  │  │  │ │
│  │  │  │  │   - npm          │  │  │  │ │
│  │  │  │  │   - Filesystem   │  │  │  │ │
│  │  │  │  └──────────────────┘  │  │  │ │
│  │  │  └────────────────────────┘  │  │ │
│  │  └──────────────────────────────┘  │ │
│  └────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

---

## API Example

```javascript
// Khoi tao VM
const emulator = new V86Starter({
    wasm_path: "v86.wasm",
    memory_size: 512 * 1024 * 1024,  // 512MB RAM
    vga_memory_size: 8 * 1024 * 1024,  // 8MB VRAM
    
    screen_container: document.getElementById("screen"),
    
    bios: { url: "seabios.bin" },
    vga_bios: { url: "vgabios.bin" },
    
    // Alpine Linux
    cdrom: { url: "alpine.iso" },
    
    autostart: true,
});

// Listen events
emulator.add_listener("emulator-ready", () => {
    console.log("VM ready!");
});

emulator.add_listener("serial0-output-char", (char) => {
    console.log(char);
});

// Control
emulator.stop();
emulator.restart();
await emulator.save_state();
```

---

## Luu y quan trong

### Browser requirements
- Modern browser (Chrome/Firefox/Edge)
- HTTPS hoac localhost
- 2GB+ RAM recommended
- WebAssembly support

### Security headers (neu deploy production)

```javascript
// Express.js example
app.use((req, res, next) => {
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  next();
});
```

### Performance tips

1. Tang RAM allocation
```javascript
memory_size: 1024 * 1024 * 1024  // 1GB
```

2. Enable SharedArrayBuffer
```html
<!-- Can COOP/COEP headers -->
```

3. Use CDN cho static files
```javascript
wasm_path: "https://cdn.example.com/v86.wasm"
```

---

## Troubleshooting

### VM khong boot
- Check console log
- Try tang RAM
- Check image path

### Slow performance
- Tang memory allocation
- Try Alpine thay vi Ubuntu
- Enable SharedArrayBuffer

### Network khong hoat dong
```javascript
network_relay_url: "wss://relay.widgetry.org/"
```

---

## Resources

### Official
- v86: https://github.com/copy/v86
- v86 Demo: https://copy.sh/v86/
- Alpine: https://alpinelinux.org/
- Node.js: https://nodejs.org/

### Alternatives
- WebVM: https://webvm.io/ (Commercial)
- JSLinux: https://bellard.org/jslinux/
- WebContainers: https://webcontainers.io/ (Khong phai full Linux)

### Tutorials
- Xem `QUICKSTART.md` - Nhanh nhat
- Xem `BUILD_GUIDE.md` - Chi tiet
- Xem `COMPARISON.md` - So sanh

---

## Next Steps

1. **Bat dau:**
   ```bash
   open webvm.html  # Xem demo
   ```

2. **Thu nghiem:**
   ```bash
   open QUICKSTART.md  # Follow guide
   ```

3. **Build production:**
   ```bash
   ./build-ubuntu-minimal.sh
   ```

4. **Custom:**
   ```bash
   # Edit scripts theo nhu cau
   vim build-ubuntu-minimal.sh
   ```

---

## FAQ

**Q: Phuong an nao tot nhat?**
A: Alpine Linux (50MB) - Nhe, nhanh, co san.

**Q: Can Internet de chay?**
A: Khong, chay hoan toan offline sau khi download.

**Q: Performance nhu the nao?**
A: Khoang 30-50% native speed, du cho hau het use case.

**Q: Co chay duoc Python khong?**
A: Co, cai qua apk (Alpine) hoac apt (Ubuntu).

**Q: Kich thuoc toi thieu?**
A: 20MB voi Buildroot, nhung kho. De nhat la Alpine 50MB.

**Q: Can server backend khong?**
A: Khong, 100% client-side. Chi can static file hosting.

**Q: Bao mat nhu the nao?**
A: Sandbox trong browser, khong truy cap host filesystem.

---

Made with v86 + Alpine Linux + Node.js
