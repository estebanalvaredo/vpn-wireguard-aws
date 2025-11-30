# Testing the VPN

## 1. Verify outbound IP

curl -s https://checkip.amazonaws.com

Expected output: your EC2 public IP (screenshot 16).

## 2. Ping the VPN gateway

ping 10.10.0.1

## 3. Verify handshake

sudo wg show

(see screenshot 17)
