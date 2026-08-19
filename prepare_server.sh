#!/usr/bin/bash
# RUN AS ROOT

# Checking domains
curl -s ipinfo.io
curl -s -o /dev/null -w "%{http_code}\n" https://aistudio.google.com
curl -s -o /dev/null -w "%{http_code}\n" https://gemini.google.com

# Installing essential packages
apt update && apt upgrade
apt install -y lsd bat ripgrep fd-find fzf git curl wget unzip nftables gdu tmux tcpdump

# Cloning repo
git clone --depth 1 https://github.com/Indar4ik/vpn

# SSH config corrections
cp -f /root/vpn/99-hardening.conf /etc/ssh/sshd_config.d/
systemctl restart ssh

# Configure .bashrc&.vimrc
ln -sf /root/vpn/.bashrc /root/
ln -sf /root/vpn/.vimrc /root/

# Configure firewall
cp -f /root/vpn/nftables.conf /etc/

# Installing xray
cd /tmp
curl -LO https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip
unzip Xray-linux-64.zip -d xray-dist

install -m 755 xray-dist/xray /usr/local/bin/xray
mkdir -p /usr/local/share/xray /usr/local/etc/xray /var/log/xray
install -m 644 xray-dist/geoip.dat xray-dist/geosite.dat /usr/local/share/xray/
xray version

# Generating Xray secrets
xray x25519 >> keys
xray uuid >> keys
openssl rand -hex 8 >> keys

# Add xray user
useradd -r -M -s /usr/sbin/nologin xray

# Add systemd xray unit
cp -f /root/vpn/xray.service /etc/systemd/system/

# Add xray config
cp -f /root/vpn/config.json /usr/local/etc/xray/

chown root:xray /usr/local/etc/xray/config.json
chmod 640 /usr/local/etc/xray/config.json

xray -test -config /usr/local/etc/xray/config.json
chown -R xray:xray /var/log/xray

# Starting Xray
systemctl daemon-reload
#systemctl start Xray

# Your key
echo vless://UUID@IP:443?type=tcp&security=reality&encryption=none&flow=xtls-rprx-vision&sni=YOUR_SNI&fp=chrome&pbk=PUBLIC_KEY&sid=SHORT-ID#hel-reality
