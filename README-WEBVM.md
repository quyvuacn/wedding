# WebVM - Chay Linux + Node.js tren Browser

Xay dung ban ISO Ubuntu/Linux nhe chay truc tiep tren web browser voi Node.js, khong can server backend.

## Chon nhanh

| Kich thuoc | Phuong an | Thoi gian | Recommendation |
|-----------|-----------|-----------|----------------|
| **50MB** | Alpine Linux | 5 phut | ⭐⭐⭐⭐⭐ Best choice |
| **60MB** | Ubuntu Super Minimal | 15 phut | ⭐⭐⭐ Experimental |
| **100MB** | Ubuntu Minimal | 60 phut | ⭐⭐⭐⭐ Production |

## Quick Start (5 phut)

```bash
# 1. Mo demo UI
open webvm.html

# 2. Doc huong dan nhanh
cat QUICKSTART.md

# 3. Chon phuong an tu COMPARISON.md
```

## Build Scripts

### Alpine Linux (De xuat)
```bash
./build-webvm.sh
# Output: 50MB, ready to use
# Time: 30 phut
```

### Ubuntu Minimal
```bash
./build-ubuntu-minimal.sh
# Output: 80-120MB, APT support
# Time: 60 phut
```

### Ubuntu Super Minimal
```bash
./build-ubuntu-super-minimal.sh
# Output: 40-60MB, chi Node.js
# Time: 15 phut
```

## Project Structure

```
workspace/
├── webvm.html                      # Demo UI (mo ngay)
├── SUMMARY.md                      # Tong quan project
├── QUICKSTART.md                   # Huong dan 5 phut
├── BUILD_GUIDE.md                  # Chi tiet build
├── COMPARISON.md                   # So sanh phuong an
│
├── build-webvm.sh                  # Build Alpine (50MB)
├── build-ubuntu-minimal.sh         # Build Ubuntu (100MB)
└── build-ubuntu-super-minimal.sh   # Build Ubuntu (60MB)
```

## Features

- ✓ Chay Linux hoan chinh trong browser
- ✓ Node.js 18.x pre-installed
- ✓ Khong can server backend
- ✓ 100% client-side (WebAssembly)
- ✓ Filesystem, networking support
- ✓ Terminal day du
- ✓ Size toi uu (50-100MB)

## Tech Stack

```
Browser
  └─ v86.wasm (JavaScript x86 emulator)
      └─ Linux Kernel
          └─ Alpine Linux / Ubuntu
              └─ Node.js 18.x
```

## Use Cases

- Hoc lap trinh Node.js
- Demo app truc tiep tren web
- Online IDE
- Playground cho code
- Education platform
- Embedded trong product

## Requirements

- Modern browser (Chrome/Firefox/Edge)
- 2GB+ RAM recommended
- HTTPS hoac localhost
- WebAssembly support

## Documentation

1. **SUMMARY.md** - Tong quan, bat dau tu day
2. **QUICKSTART.md** - Cach nhanh nhat (5 phut)
3. **COMPARISON.md** - So sanh chi tiet cac phuong an
4. **BUILD_GUIDE.md** - Huong dan build day du
5. **webvm.html** - Demo UI va code example

## Getting Started

### Option 1: Xem demo (1 phut)
```bash
open webvm.html
```

### Option 2: Build Alpine (30 phut)
```bash
./build-webvm.sh
cd webvm-dist
python3 -m http.server 8080
open http://localhost:8080
```

### Option 3: Build Ubuntu (60 phut)
```bash
./build-ubuntu-minimal.sh
cd ubuntu-minimal-dist
python3 -m http.server 8080
open http://localhost:8080
```

## Example Usage

Sau khi boot vao Linux:

```bash
# Check Node.js
node --version

# Hello World
node -e "console.log('Hello from WebVM')"

# HTTP Server
cat > server.js << 'EOF'
require('http').createServer((req, res) => {
  res.end('Hello from Browser Linux!');
}).listen(3000);
EOF

node server.js
```

## Performance

- Boot time: 10-20s
- Node.js performance: ~50% native
- Memory: 50-150MB idle
- Suitable for: Development, education, demos

## Comparison

| Metric | Alpine | Ubuntu Minimal | Ubuntu Super |
|--------|--------|----------------|--------------|
| Size | 50MB | 100MB | 60MB |
| Boot | 10s | 20s | 15s |
| Package manager | apk | apt | none |
| Difficulty | Easy | Medium | Medium |
| Production | ✓ | ✓ | Experimental |

## Resources

- v86: https://github.com/copy/v86
- Alpine: https://alpinelinux.org/
- Node.js: https://nodejs.org/
- Demo: https://copy.sh/v86/

## FAQ

**Q: Can Internet khong?**
A: Khong, chay 100% offline sau khi download files.

**Q: Performance ra sao?**
A: Khoang 30-50% native speed, du cho dev/education.

**Q: Phuong an nao tot nhat?**
A: Alpine Linux (50MB) - nhe, nhanh, du features.

**Q: Bao mat?**
A: Sandbox trong browser, khong truy cap host system.

**Q: Toi uu size hon nua?**
A: Co, dung Buildroot (20MB) nhung rat kho config.

## Next Steps

1. Read `SUMMARY.md` - Hieu tong quan
2. Try `webvm.html` - Xem demo
3. Follow `QUICKSTART.md` - Build thu
4. Choose from `COMPARISON.md` - Chon phuong an
5. Build production - Deploy

## License

MIT

---

Made with v86, Alpine Linux, and Node.js
