#!/bin/bash
set -e

# Ubuntu SUPER Minimal - Chi Node.js + Busybox
# Target: 40-60MB

WORKDIR="ubuntu-super-minimal"
OUTPUT="ubuntu-super-minimal-dist"

echo "=========================================="
echo "  Ubuntu SUPER Minimal"
echo "  Target: 40-60MB (chi Node.js + busybox)"
echo "=========================================="

cleanup() {
    sudo rm -rf "$WORKDIR" "$OUTPUT"
    mkdir -p "$WORKDIR" "$OUTPUT"
}

build() {
    cd "$WORKDIR"
    
    echo ""
    echo "Tao rootfs minimal..."
    
    # Tao structure co ban
    mkdir -p rootfs/{bin,sbin,etc,proc,sys,dev,tmp,home,root,usr/{bin,lib,lib64},var}
    
    sudo debootstrap \
        --variant=minbase \
        --include=bash,busybox-static,ca-certificates \
        jammy \
        temp-rootfs \
        http://archive.ubuntu.com/ubuntu/
    
    echo "Download va cai Node.js..."
    
    # Download Node.js binary (standalone)
    wget https://nodejs.org/dist/v18.18.0/node-v18.18.0-linux-x64.tar.xz
    tar -xf node-v18.18.0-linux-x64.tar.xz
    
    # Copy chi nhung file can thiet
    sudo cp -r node-v18.18.0-linux-x64/bin/* rootfs/usr/bin/
    sudo cp -r node-v18.18.0-linux-x64/lib/* rootfs/usr/lib/
    
    # Copy busybox va basic tools tu temp
    sudo cp temp-rootfs/bin/bash rootfs/bin/
    sudo cp temp-rootfs/bin/busybox rootfs/bin/
    sudo cp -r temp-rootfs/lib/* rootfs/lib/ 2>/dev/null || true
    sudo cp -r temp-rootfs/lib64/* rootfs/lib64/ 2>/dev/null || true
    
    # Setup busybox symlinks
    sudo chroot rootfs /bin/busybox --install -s
    
    # Basic config files
    sudo bash -c "cat > rootfs/etc/passwd << 'EOF'
root:x:0:0:root:/root:/bin/bash
webvm:x:1000:1000:WebVM User:/home/webvm:/bin/bash
EOF"
    
    sudo bash -c "cat > rootfs/etc/group << 'EOF'
root:x:0:
webvm:x:1000:
EOF"
    
    sudo bash -c "cat > rootfs/root/.bashrc << 'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export PS1='\\u@webvm:\\w\\$ '

clear
echo \"===========================================\"
echo \"  Ubuntu Super Minimal - WebVM\"
echo \"===========================================\"
echo \"\"
echo \"Node: \$(node --version)\"
echo \"npm: \$(npm --version)\"
echo \"\"
echo \"Rootfs size: ~50MB\"
echo \"Packages: Node.js + Busybox only\"
echo \"\"
echo \"Test: node -e \\\"console.log('Hello')\\\"\"
echo \"===========================================\"
EOF"
    
    # Cleanup
    sudo rm -rf temp-rootfs
    rm -rf node-v18.18.0-linux-x64*
    
    # Tao tar
    echo ""
    echo "Tao rootfs archive..."
    sudo tar -czf "$OUTPUT/ubuntu-super-minimal.tar.gz" -C rootfs .
    
    SIZE=$(du -h "$OUTPUT/ubuntu-super-minimal.tar.gz" | cut -f1)
    echo ""
    echo "Done! Size: $SIZE"
}

create_dockerfile() {
    cat > "$OUTPUT/Dockerfile" << 'EOF'
FROM scratch
ADD ubuntu-super-minimal.tar.gz /
ENV PATH=/usr/bin:/bin:/usr/sbin:/sbin
CMD ["/bin/bash"]
EOF

    cat > "$OUTPUT/README.md" << 'EOF'
# Ubuntu Super Minimal

Kich thuoc: 40-60MB (compressed)

## Bao gom:
- Node.js 18.x
- Busybox (thay the coreutils)
- Bash shell
- Basic libraries

## Khong bao gom:
- APT/package manager
- Systemd
- GUI
- Python, Perl, etc
- Docs, locales

## Su dung

### Docker:
```bash
docker build -t ubuntu-super-minimal .
docker run -it ubuntu-super-minimal
```

### v86:
```javascript
filesystem: {
    baseurl: "ubuntu-rootfs/",
    basefs: "ubuntu-base.json",
}
```

### Test:
```bash
node -e "console.log('Works!')"
```
EOF
}

cleanup
build
create_dockerfile

echo ""
echo "Output: $OUTPUT/"
ls -lh "$OUTPUT"
