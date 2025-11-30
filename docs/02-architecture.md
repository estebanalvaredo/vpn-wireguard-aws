# Architecture

## Overview
The VPN architecture consists of:

- 1x EC2 instance (Ubuntu 22.04, t2.micro)
- Public IPv4 (Elastic IP optional)
- Security Group allowing:
  - SSH (22/tcp) from admin IP
  - WireGuard (51820/udp) from 0.0.0.0/0
- WireGuard server (10.10.0.1/24)
- WireGuard local client (10.10.0.2/32)


