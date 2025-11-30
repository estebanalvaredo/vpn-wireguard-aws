# Manual Deployment – AWS WireGuard VPN (EC2 + Ubuntu 22.04)

This document covers the full manual deployment of a WireGuard VPN server on AWS.
Each major step includes the corresponding screenshot reference (stored under `docs/screenshots/`).

---

## 1. Launch EC2 Instance (Ubuntu 22.04)

1. Create a key pair in **eu-west-1**.
   - **Screenshot:** `01-console-keypair-created.png`

2. Create the Security Group `wg-vpn-01`
   - Allow SSH (22/tcp) from admin IP
   - Allow WireGuard (51820/udp) from 0.0.0.0/0
   - **Screenshot:** `02-security-group-ports.png`

3. Launch an EC2 instance:
   - AMI: Ubuntu 22.04 LTS
   - Instance type: t2.micro
   - Security Group: `wg-vpn-01`
   - Key Pair: your downloaded PEM
   - **Screenshot:** `03-console-ec2-launch-wizard.png`

4. (Optional) Allocate and associate an Elastic IP
   - **Screenshot:** `04-eip-associated.png`

5. Confirm instance details
   - **Screenshot:** `05-instance-details-ip.png`

6. SSH into the instance
   - **Screenshot:** `06-ssh-connected.png`

---

## 2. Install WireGuard on EC2

Connect via SSH:

```
ssh -i <your-key.pem> ubuntu@<SERVER_PUBLIC_IP>
```

Update system and install WireGuard:

```
sudo apt update && sudo apt upgrade -y
sudo apt install -y wireguard wireguard-tools qrencode iptables-persistent
```

- **Screenshot:** `07-wireguard-install-start.png`
- **Screenshot:** `08-wireguard-installed.png`

Enable IP forwarding:

```
sudo sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf
```

---

## 3. Generate Server Keys

```
sudo -i
cd /etc/wireguard
umask 077
wg genkey | tee server_private.key | wg pubkey > server_public.key
exit
```

Verify:

```
sudo ls -l /etc/wireguard
```

- **Screenshot:** `09-server-keys-generated.png`

---

## 4. Create Server Configuration (`wg0.conf`)

Open the file:

```
sudo nano /etc/wireguard/wg0.conf
```

Paste:

```
[Interface]
PrivateKey = <SERVER_PRIVATE_KEY>
Address = 10.10.0.1/24
ListenPort = 51820
SaveConfig = true

PostUp = iptables -t nat -A POSTROUTING -s 10.10.0.0/24 -o eth0 -j MASQUERADE; iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -m state --state RELATED,ESTABLISHED -j ACCEPT
PostDown = iptables -t nat -D POSTROUTING -s 10.10.0.0/24 -o eth0 -j MASQUERADE; iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -m state --state RELATED,ESTABLISHED -j ACCEPT
```

Insert the private key automatically:

```
sudo sed -i "s|<SERVER_PRIVATE_KEY>|$(sudo cat /etc/wireguard/server_private.key)|" /etc/wireguard/wg0.conf
```

- **Screenshot:** `10-wg0-server-config.png`

---

## 5. Generate Client Keys (Local Machine)

On your macOS client:

```
mkdir -p ~/Projects/cloud-vpn/clients/client01
cd ~/Projects/cloud-vpn/clients/client01

wg genkey | tee client01_private.key | wg pubkey > client01_public.key
```

Verify:

```
ls -l
cat client01_public.key
```

- **Screenshot:** `11-client01-keys-local.png`

---

## 6. Add Client Peer to Server

Copy client public key:

```
cat ~/Projects/cloud-vpn/clients/client01/client01_public.key
```

Edit server config:

```
sudo nano /etc/wireguard/wg0.conf
```

Append:

```
[Peer]
# client01
PublicKey = <CLIENT01_PUBLIC_KEY>
AllowedIPs = 10.10.0.2/32
PersistentKeepalive = 25
```

- **Screenshot:** `12-wg0-added-client01.png`

---

## 7. Create Client Configuration (Local Machine)

Create:

```
~/Projects/cloud-vpn/clients/client01/client01.conf
```

Paste:

```
[Interface]
PrivateKey = <CLIENT01_PRIVATE_KEY>
Address = 10.10.0.2/32
DNS = 1.1.1.1, 8.8.8.8

[Peer]
PublicKey = <SERVER_PUBLIC_KEY>
Endpoint = <SERVER_PUBLIC_IP>:51820
AllowedIPs = 0.0.0.0/0, ::/0
PersistentKeepalive = 25
```

- **Screenshot:** `13-client01-conf-created.png`

---

## 8. Start WireGuard and Validate

Start service:

```
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0
sudo wg show
```

- **Screenshot:** `14-wg-show-after-start.png`

---

## 9. Connect Client and Test

### Connect using WireGuard app
- **Screenshot:** `15-client01-connected.png`

### Check outbound IP

```
curl -s https://checkip.amazonaws.com
```

- **Screenshot:** `16-client01-public-ip.png`

### Confirm handshake

```
sudo wg show
```

- **Screenshot:** `17-wg-show-client-handshake.png`

---

Deployment complete.