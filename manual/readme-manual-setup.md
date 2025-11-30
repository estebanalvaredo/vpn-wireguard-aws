# WireGuard VPN - Manual Deployment Guide

This document describes how to manually deploy a WireGuard VPN server on AWS EC2 (Ubuntu 22.04) following the Free Tier limits.

## 1. Create EC2 instance

- Region: eu-west-1
- AMI: Ubuntu 22.04 LTS
- Instance type: t2.micro
- Assign a public IP or Elastic IP
- Attach security group allowing:
  - SSH (22/tcp) from admin IP
  - WireGuard (51820/udp) from 0.0.0.0/0 or trusted IPs

## 2. Install WireGuard

sudo apt update && sudo apt install -y wireguard wireguard-tools qrencode iptables-persistent


## 3. Generate server keys

wg genkey | tee server_private.key | wg pubkey > server_public.key

## 4. Create server config

See server-wg0.conf.example.

## 5. Generate client keys locally

Use wg genkey and create config based on client-template.conf.example.

## 6. Start WireGuard

sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0
sudo wg show

## 7. Test connection

- Import client configuration into WireGuard app
- Verify handshake and outbound IP

