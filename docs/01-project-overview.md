# 🚀 Project Overview

## 🎯 What This Project Does

This project automates a complete DevOps platform on **Google Cloud Platform (GCP)** using **Ansible**.

It creates **three virtual machines** and installs one main service on each:

- 🛠️ `jenkins-vm` → Jenkins
- 🔍 `sonarqube-vm` → SonarQube
- 📦 `nexus-vm` → Nexus Repository

Each VM is also prepared with:

- 🐳 Docker Engine
- 🌐 Nginx reverse proxy
- 🔒 HTTPS certificates from Let's Encrypt
- 🖥️ Portainer for container management
- 🛡️ Basic OS hardening and firewall rules

---

## ✨ Why This Project Is Useful

Instead of manually creating servers and installing services one by one, this project gives you:

- ⚡ Faster setup
- 🔁 Repeatable deployments
- 🔐 Better secret handling with Ansible Vault
- 🧱 Clear infrastructure-as-code structure
- 🧹 Easy cleanup with one destroy workflow

---

## 🏗️ High-Level Design

```text
Your machine
    |
    | ansible-playbook / just provision
    v
GCP provisioning
    |
    | creates static IPs, firewall rules, and 3 VMs
    v
DNS setup
    |
    | creates A records in Cloudflare
    v
VM configuration
    |
    | common base + docker + nginx + certbot + portainer
    v
Service deployment
    |
    | Jenkins | SonarQube | Nexus
```

---

## 🔄 End-to-End Flow

### 1. Prepare configuration

You update:

- `group_vars/all/main.yml` for non-secret settings
- `group_vars/all/vault.yml` for sensitive values

### 2. Provision infrastructure

The `gcp_provision` role:

- Creates firewall rules
- Reserves static IP addresses
- Creates the three GCP VMs
- Generates `inventory/hosts.yml`

### 3. Configure DNS

The `dns-setup` role:

- Uses Cloudflare API
- Creates A records for project domains
- Can optionally create Portainer subdomain records

### 4. Apply the VM baseline

All VMs receive:

- Required Linux packages
- SSH hardening
- UFW firewall configuration
- Docker Engine
- Nginx + Certbot
- Portainer

### 5. Deploy application services

Each service is deployed in Docker:

- Jenkins on `jenkins-vm`
- SonarQube + PostgreSQL on `sonarqube-vm`
- Nexus Repository on `nexus-vm`

### 6. Access the platform

Expected public URLs:

- `https://jenkins.<your-domain>`
- `https://sonarqube.<your-domain>`
- `https://nexus.<your-domain>`

Optional Portainer URLs depend on `portainer_subdomains_enabled`.

---

## 🌐 Service Map

| VM | Main Service | Internal Container Port | Public Access |
|---|---|---:|---|
| `jenkins-vm` | Jenkins | `8080` | via Nginx HTTPS |
| `sonarqube-vm` | SonarQube | `9000` | via Nginx HTTPS |
| `nexus-vm` | Nexus UI | `8081` | via Nginx HTTPS |
| `nexus-vm` | Nexus Docker Registry | `5000` | direct port exposure |
| all VMs | Portainer | `9443` | localhost container bind, optional DNS/cert flow |

---

## 🔐 Security Highlights

- SSH is restricted to `admin_ip_cidr`
- Root login can be disabled
- Password authentication can be disabled
- UFW allows only required ports by default
- Secrets are stored in `group_vars/all/vault.yml`
- TLS certificates are requested with Certbot

---
