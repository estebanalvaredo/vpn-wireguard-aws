#!/bin/bash
set -e

# Install packages (no iptables-persistent, avoids cloud-init blocking)
apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wireguard wireguard-tools qrencode

# Ensure WireGuard directory
mkdir -p /etc/wireguard
cd /etc/wireguard
umask 077

# Generate server keys
wg genkey | tee server_private.key | wg pubkey > server_public.key

# Create wg0.conf
cat > /etc/wireguard/wg0.conf <<EOF
[Interface]
PrivateKey = $(cat /etc/wireguard/server_private.key)
Address = 10.10.0.1/24
ListenPort = 51820
SaveConfig = true

PostUp   = iptables -t nat -A POSTROUTING -s 10.10.0.0/24 -o eth0 -j MASQUERADE; iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -m state --state RELATED,ESTABLISHED -j ACCEPT
PostDown = iptables -t nat -D POSTROUTING -s 10.10.0.0/24 -o eth0 -j MASQUERADE; iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -m state --state RELATED,ESTABLISHED -j ACCEPT

[Peer]
PublicKey = ${client_public_key}
AllowedIPs = 10.10.0.2/32
PersistentKeepalive = 25
EOF

# Enable IP forwarding
echo "net.ipv4.ip_forward=1" | tee -a /etc/sysctl.conf
sysctl -p

# Enable + start WireGuard
systemctl enable wg-quick@wg0
systemctl start wg-quick@wg0

# Print server public key to system log
echo "---- WIREGUARD SERVER PUBLIC KEY START ----"
cat /etc/wireguard/server_public.key || true
echo "---- WIREGUARD SERVER PUBLIC KEY END ----"
