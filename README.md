# AWS WireGuard VPN – Free Tier Deployment (EC2 + Ubuntu 22.04)

This project demonstrates how to deploy a lightweight, secure VPN solution using **WireGuard** on **AWS EC2**, following best practices and AWS Free Tier limits.
It includes both a **manual deployment guide** (fully documented with screenshots) and a **Terraform-based Infrastructure-as-Code (IaC) deployment** for reproducibility and automation.

The goal is to provide a polished, real-world project suitable for a **Cloud Support Engineer / Cloud Engineer portfolio**.

---

##  Features

- AWS Free Tier–compatible (t2.micro)
- Ubuntu 22.04 LTS server
- Secure VPN using WireGuard
- Client keys generated **locally** and never committed
- Full documentation with numbered screenshots
- Manual deployment + automated Terraform deployment
- Clean, production-grade repository structure
- Professional documentation suitable for interviews

---

##  Repository Structure

```
cloud-vpn/
│
├── README.md
├── .gitignore
│
├── manual/                         # Example configs + manual deployment steps
│   ├── server-wg0.conf.example
│   ├── client-template.conf.example
│   └── readme-manual-setup.md
│
├── docs/                           # Full documentation + screenshots
│   ├── 01-project-overview.md
│   ├── 02-architecture.md
│   ├── 03-manual-deploy.md
│   ├── 04-client-setup.md
│   ├── 05-testing.md
│   ├── 06-terraform-deploy.md     # Terraform IaC guide
│   └── screenshots/
│       ├── 01-console-keypair-created.png
│       ├── 02-security-group-ports.png
│       ├── 03-ec2-launch-wizard.png
│       ├── 04-eip-associated.png
│       ├── 05-instance-details-ip.png
│       ├── 06-ssh-connected.png
│       ├── 07-wireguard-install-start.png
│       ├── 08-wireguard-installed.png
│       ├── 09-server-keys-generated.png
│       ├── 10-wg0-server-config.png
│       ├── 11-client01-keys-local.png
│       ├── 12-wg0-added-client01.png
│       ├── 13-client01-conf-created.png
│       ├── 14-wg-show-after-start.png
│       ├── 15-client01-connected.png
│       ├── 16-client01-public-ip.png
│       ├── 17-client-handshake.png
│       ├── 18-terraform-init.png
│       ├── 19-terraform-plan.png
│       ├── 20-terraform-apply.png
│       ├── 21-terraform-output-ip.png
│       ├── 22-server-public-key-log.png
│       ├── 23-wg-show-server-tf.png
│       ├── 24-client-connected-tf.png
│       └── 26-terraform-handshake.png
│
└── terraform/                      # Terraform IaC automation
    ├── provider.tf
    ├── variables.tf
    ├── main.tf
    ├── outputs.tf
    ├── user-data.sh
    ├── terraform.tfvars.example
    └── terraform.tfvars           # ignored (contains sensitive values)
```

---

##  Documentation Overview

Full documentation is included inside the `docs/` directory:

- **01-project-overview.md** — High-level description & scope
- **02-architecture.md** — Network + component architecture diagram
- **03-manual-deploy.md** — Full manual EC2 + WireGuard deployment (with screenshots)
- **04-client-setup.md** — Client configuration (macOS, iOS, Windows, Linux)
- **05-testing.md** — DNS leak tests, connectivity tests, handshake verification
- **06-terraform-deploy.md** — Full Terraform IaC automation guide

Example configuration files are available in the `manual/` directory.

---

##  Security Notes

- **Private keys** (`*.key`, `client*.conf`) are never committed — `.gitignore` enforces this.
- Client keys are generated **locally only**.
- WireGuard server keys are generated **inside the EC2 instance** using `cloud-init` (user-data).
- Public key retrieval is done via:
  - EC2 **system logs**, or
  - SSH access after deployment.
- Always restrict SSH access to your **specific IP address**.
- If publishing this project publicly:
  - Destroy/deallocate all EC2 resources,
  - Rotate all keys.

---

##  Terraform Deployment

A complete Infrastructure-as-Code deployment is included in the `terraform/` directory.

Terraform automates:

- EC2 provisioning (Free Tier)
- Security group creation
- Installation & configuration of WireGuard via `user-data`
- Automatic generation of server keys
- Public key extraction via EC2 system log
- Output of server public IP

Details are fully documented in:

 `docs/06-terraform-deploy.md`

---

##  Teardown

To remove all Terraform-managed resources:

```bash
terraform destroy
```

To remove manually deployed resources (if any):

- Terminate EC2 instance
- Delete Security Group
- Delete Elastic IP
- Remove SSH Key Pair (optional)

---

