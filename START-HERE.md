# BAT DAU TU DAY

## Ban muon gi?

### 1. Xem demo ngay (1 phut)
```bash
open webvm.html
```
File nay co:
- UI demo day du
- Huong dan tich hop
- Code examples

---

### 2. Hieu project nay lam gi (5 phut)
```bash
cat README-WEBVM.md
```
Hoac xem `SUMMARY.md` de biet:
- Tech stack
- Architecture
- Use cases

---

### 3. Build va chay ngay (30 phut)

#### Alpine Linux - 50MB (De xuat)
```bash
# Doc huong dan
cat QUICKSTART.md

# Build
./build-webvm.sh

# Chay
cd webvm-dist
python3 -m http.server 8080
open http://localhost:8080
```

#### Ubuntu Minimal - 100MB
```bash
./build-ubuntu-minimal.sh
cd ubuntu-minimal-dist
python3 -m http.server 8080
```

#### Ubuntu Super - 60MB
```bash
./build-ubuntu-super-minimal.sh
cd ubuntu-super-minimal-dist
python3 -m http.server 8080
```

---

### 4. So sanh phuong an (10 phut)
```bash
cat COMPARISON.md
```

Chon dua vao:
- Kich thuoc can
- Features can
- Thoi gian co
- Kinh nghiem

---

### 5. Build custom (2 gio)
```bash
cat BUILD_GUIDE.md
```

Day la huong dan chi tiet de:
- Build tu dau
- Custom packages
- Optimize size
- Advanced config

---

## Decision Tree

```
Can gi?
│
├─ Xem demo
│  └─ open webvm.html
│
├─ Build nhanh nhat
│  └─ Alpine Linux (50MB)
│     └─ ./build-webvm.sh
│
├─ Build Ubuntu
│  ├─ Can APT?
│  │  ├─ YES → Ubuntu Minimal (100MB)
│  │  │        ./build-ubuntu-minimal.sh
│  │  └─ NO  → Ubuntu Super (60MB)
│  │           ./build-ubuntu-super-minimal.sh
│  │
│  └─ Khong chac
│     └─ Doc COMPARISON.md truoc
│
└─ Custom build
   └─ Doc BUILD_GUIDE.md
```

---

## Files tong quan

| File | Muc dich | Thoi gian doc |
|------|----------|---------------|
| **START-HERE.md** | File nay, bat dau tu day | 2 phut |
| **README-WEBVM.md** | Overview du an | 5 phut |
| **SUMMARY.md** | Tong quan ky thuat | 10 phut |
| **QUICKSTART.md** | Huong dan nhanh | 5 phut |
| **COMPARISON.md** | So sanh phuong an | 10 phut |
| **BUILD_GUIDE.md** | Huong dan build day du | 30 phut |
| **webvm.html** | Demo UI | Try now |

---

## Recommended Path

### Beginner
1. `webvm.html` - Xem demo
2. `QUICKSTART.md` - Follow guide
3. Build Alpine Linux
4. Done!

### Intermediate
1. `COMPARISON.md` - Chon phuong an
2. `BUILD_GUIDE.md` - Hieu kỹ thuật
3. Build Ubuntu Minimal
4. Custom theo nhu cau

### Expert
1. `BUILD_GUIDE.md` - Advanced config
2. Build Buildroot
3. Optimize everything
4. Production deploy

---

## Cau hoi thuong gap

**Moi lap trinh, bat dau tu dau?**
→ `webvm.html` → `QUICKSTART.md` → Build Alpine

**Muon Ubuntu thay vi Alpine?**
→ `COMPARISON.md` → Chon Ubuntu Minimal or Super

**Can size nho nhat?**
→ Alpine 50MB (hoac Buildroot 20MB neu expert)

**Can production-ready?**
→ Ubuntu Minimal (100MB) voi APT support

**Chi thu nghiem?**
→ `webvm.html` la du

**Muon hieu sau?**
→ `SUMMARY.md` → `BUILD_GUIDE.md`

---

## Scripts overview

| Script | Output | Time | Use case |
|--------|--------|------|----------|
| `build-webvm.sh` | Alpine 50MB | 30 min | General purpose |
| `build-ubuntu-minimal.sh` | Ubuntu 100MB | 60 min | Need APT |
| `build-ubuntu-super-minimal.sh` | Ubuntu 60MB | 15 min | Node.js only |

---

## Quick Commands

```bash
# Xem demo
open webvm.html

# Build nhanh nhat
./build-webvm.sh

# So sanh
cat COMPARISON.md

# Huong dan nhanh
cat QUICKSTART.md

# Full guide
cat BUILD_GUIDE.md
```

---

**De xuat: Bat dau voi `webvm.html`, sau do `QUICKSTART.md`**

Good luck!
