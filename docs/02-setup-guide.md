# ⚙️ Setup Guide

## ✅ Prerequisites

Before running the project, make sure you have:

- 🐧 Linux or macOS shell environment
- 🧰 Ansible installed
- ☁️ A GCP project with billing enabled
- 🔑 A GCP service account key JSON file
- 🌍 A domain managed in Cloudflare
- 🔐 A local SSH public key
- 📝 `just` installed if you want shortcut commands

---

## 📁 Important Files

### Non-secret configuration

File: `group_vars/all/main.yml`

Use this file to set:

- `project_id`
- `region`
- `zone`
- `my_domain`
- `letsencrypt_email`
- `admin_ip_cidr`
- VM sizing and image settings

### Secret configuration

File: `group_vars/all/vault.yml`

Create it from:

- `group_vars/all/vault.yml.example`

It should contain:

- `vault_service_account_file`
- `vault_admin_public_key`
- `vault_cloudflare_api_token`
- `vault_jenkins_admin_password`
- `vault_sonarqube_admin_password`

---

## 🔐 Create the Vault File

### 1. Copy the example

```bash
cp group_vars/all/vault.yml.example group_vars/all/vault.yml
```

### 2. Edit the values

Replace the placeholders with your real values.

### 3. Encrypt the file

```bash
ansible-vault encrypt group_vars/all/vault.yml --vault-password-file secrets/.vault_pass.txt
```

If you prefer project shortcuts:

```bash
just vault-create
```

After the file exists, edit it with:

```bash
just vault-edit
```

---

## 🧾 Configure `main.yml`

At minimum, review these values carefully:

| Variable | What it means |
|---|---|
| `project_id` | Your Google Cloud project ID |
| `region` | GCP region for reserved IPs |
| `zone` | GCP zone for the VM instances |
| `network_name` | Existing VPC name or your custom network |
| `create_custom_network` | Whether Ansible should create a VPC |
| `ssh_user` | Linux user for SSH and remote configuration |
| `admin_ip_cidr` | Your public IP in CIDR format for SSH restriction |
| `my_domain` | Root domain, for example `example.com` |
| `letsencrypt_email` | Email used by Certbot |

---

## ▶️ Provision the Environment

### Option A: use `just`

```bash
just provision
```

### Option B: use Ansible directly

```bash
ansible-playbook playbooks/provision.yml --vault-password-file secrets/.vault_pass.txt
```

---

## 🧠 What Happens During Provisioning

When you run `provision.yml`, the project performs these stages:

1. ☁️ Creates firewall rules in GCP
2. 🌐 Reserves static public IPs
3. 🖥️ Creates three VM instances
4. 🗂️ Generates `inventory/hosts.yml`
5. 🌍 Creates DNS records in Cloudflare
6. 🛡️ Applies baseline Linux hardening
7. 🐳 Installs Docker
8. 🔒 Configures Nginx and Let's Encrypt
9. 🚀 Deploys Jenkins, SonarQube, Nexus, and Portainer

---

## 🔍 Expected Public Endpoints

After a successful run, you should be able to open:

- `https://jenkins.<your-domain>`
- `https://sonarqube.<your-domain>`
- `https://nexus.<your-domain>`

If Portainer DNS is enabled, you may also use:

- `https://portainer-jenkins.<your-domain>`
- `https://portainer-sonarqube.<your-domain>`
- `https://portainer-nexus.<your-domain>`

---

## 🧪 Post-Deployment Validation Checklist

- `inventory/hosts.yml` contains real VM IPs
- SSH works to each VM with the configured user
- Jenkins opens over HTTPS
- SonarQube opens over HTTPS
- Nexus opens over HTTPS
- Portainer container is running on each VM
- Certificates exist under `/etc/letsencrypt/live/`

---

## 🧹 Destroy the Environment

To remove the created infrastructure:

```bash
just destroy
```

Equivalent direct command:

```bash
ansible-playbook playbooks/destroy.yml -e confirm_destroy=true --vault-password-file secrets/.vault_pass.txt
```

This removes:

- VM instances
- Reserved static IPs
- Firewall rules
- Optional custom network

---

## ⚠️ Setup Notes

- Keep `secrets/.vault_pass.txt` out of version control.
- Do not commit decrypted `vault.yml`.
- The DNS automation depends on Cloudflare values being present in the vault.
- Let's Encrypt requires the domains to resolve correctly before certificate issuance.
