# Terraform Deployment Guide (Automated WireGuard Server on AWS)

This document explains how to deploy the WireGuard VPN server using Terraform.
The deployment uses AWS Free Tier resources and cloud-init automation (`user-data`) to install and configure WireGuard.

---

## 1. Prerequisites

- Terraform 1.4+ (1.14 recommended)
- AWS CLI configured with `aws configure`
- Existing SSH key-pair in AWS (e.g. `vpn-wg-key-01`)
- Client public key generated locally (see `04-client-setup.md`)

---

## 2. Terraform Files Overview

The Terraform module includes the following files:

```
provider.tf
variables.tf
main.tf
outputs.tf
user-data.sh
terraform.tfvars.example
```

---

## 3. Required Variables

Create a `terraform.tfvars` file:

```hcl
aws_region        = "eu-west-1"
instance_type     = "t2.micro"
server_name       = "vpn-wg-server-tf"
admin_ip          = "YOUR_PUBLIC_IP/32"
client_public_key = "BASE64_PUBLIC_KEY_FROM_CLIENT"
ssh_key_name      = "vpn-wg-key-01"
```

> **Do not commit this file to GitHub.**

---

## 4. Initialize Terraform

```bash
terraform init
```

---

## 5. Review the Execution Plan

```bash
terraform plan -out=tfplan
```

---

## 6. Apply Deployment

```bash
terraform apply "tfplan"
```

Terraform will create:

- EC2 t2.micro
- Security Group
- Automatic WireGuard installation

---

## 7. Retrieve the Server Public Key (System Log)

User-data prints the server public key into the EC2 system log.

### Via AWS Console
1. EC2 → Instances
2. Select instance
3. Actions → Monitor & Troubleshoot → Get system log
4. Look for:

```
---- WIREGUARD SERVER PUBLIC KEY START ----
<server_public_key_here>
---- WIREGUARD SERVER PUBLIC KEY END ----
```

### Via AWS CLI

```bash
aws ec2 get-console-output \
  --instance-id <INSTANCE_ID> \
  --region eu-west-1 \
  --output text | sed -n '/PUBLIC KEY START/,/PUBLIC KEY END/p'
```

---

## 8. Configure the Client

Edit your `client01.conf`:

- Replace `PublicKey` with server public key
- Replace `Endpoint` with Terraform-provided public IP

Activate via macOS WireGuard app.

---

## 9. Validate Connectivity

### Check public IP:

```bash
curl -s https://checkip.amazonaws.com
```

### Check handshake:

```bash
sudo wg show
```

---

## 10. Destroy Infrastructure

```bash
terraform destroy
```

---
