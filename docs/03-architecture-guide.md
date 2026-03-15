# 🧱 Architecture Guide

## 📦 Repository Layout

```text
automated-setup-infrastructure/
├── docs/                  # Friendly project documentation
├── group_vars/all/        # Shared config and encrypted secrets
├── inventory/             # Example and generated inventory
├── playbooks/             # Main Ansible entry points
├── roles/                 # Reusable automation units
├── scripts/               # Helper scripts
├── secrets/               # Local vault password file (gitignored)
├── Justfile               # Shortcut commands
├── README.md              # Main project summary
└── PROJECT_STRUCTURE.md   # Additional structural explanation
```

---

## 🎭 Playbooks

### `playbooks/provision.yml`

This is the main automation flow.

It runs six stages:

1. `gcp_provision` on `localhost`
2. `dns-setup` on `localhost`
3. Base configuration on `app_hosts`
4. Jenkins deployment on `jenkins`
5. SonarQube deployment on `sonarqube`
6. Nexus deployment on `nexus`

### `playbooks/destroy.yml`

This playbook removes the GCP resources created by the project.

It requires:

- `confirm_destroy=true`

This safety check prevents accidental teardown.

### `playbooks/site.yml`

This is available as an additional entry point if you want a broader top-level playbook pattern.

---

## 🛠️ Roles and Responsibilities

| Role | Purpose |
|---|---|
| `gcp_provision` | Creates network resources, static IPs, VM instances, and renders inventory |
| `dns-setup` | Creates or updates Cloudflare DNS A records |
| `common_base` | Installs baseline packages, creates admin user, hardens SSH, enables UFW |
| `docker_engine` | Installs Docker Engine, Compose plugin, and Docker Python support |
| `nginx_certbot` | Configures Nginx reverse proxy and Let's Encrypt certificates |
| `portainer` | Runs Portainer CE in Docker |
| `jenkins` | Installs host extras and runs Jenkins in Docker |
| `sonarqube` | Tunes kernel settings and runs PostgreSQL + SonarQube in Docker |
| `nexus` | Runs Nexus Repository 3 in Docker and prints bootstrap guidance |

---

## 🔄 Provisioning Flow in Detail

### Stage 1: GCP provisioning

Role: `gcp_provision`

Main actions:

- Optional VPC creation
- SSH firewall rule restricted by `admin_ip_cidr`
- Web firewall rule for ports `80` and `443`
- Static public IP reservation
- VM creation from Ubuntu 22.04 image family
- SSH wait check
- Dynamic inventory generation

Output:

- `inventory/hosts.yml`
- In-memory host groups for later plays

### Stage 2: DNS automation

Role: `dns-setup`

Main actions:

- Validates required DNS variables
- Resolves public IPs if needed
- Creates Cloudflare A records
- Supports optional Portainer records

Important dependency:

- `vault_cloudflare_api_token`

### Stage 3: Baseline VM setup

Roles:

- `common_base`
- `docker_engine`
- `nginx_certbot`
- `portainer`

Main actions:

- Install OS packages and security tooling
- Create SSH admin user
- Configure SSH and UFW
- Install Docker
- Install and configure Nginx
- Request Let's Encrypt certificates
- Start Portainer

### Stage 4-6: Application services

Roles:

- `jenkins`
- `sonarqube`
- `nexus`

These roles deploy the main application containers with persistent Docker volumes.

---

## 🗂️ Variables Model

### `group_vars/all/main.yml`

Contains non-secret settings such as:

- GCP project and region
- VM image and size
- Domain values
- Service ports
- Security options
- Instance definitions

### `group_vars/all/vault.yml`

Contains secret values such as:

- GCP service account file path
- SSH public key path
- Cloudflare API token
- Service admin passwords

The project expects this file to be encrypted with **Ansible Vault**.

---

## 🖥️ Inventory Model

The generated inventory creates these host groups:

- `gcp_controller`
- `jenkins`
- `sonarqube`
- `nexus`
- `app_hosts`

Meaning:

- `gcp_controller` is used for local infrastructure operations
- `app_hosts` includes all three remote VMs
- Service-specific groups target only one VM each

---

## 🌐 Network and Access Pattern

Public access:

- `80/tcp` for HTTP challenge and redirect
- `443/tcp` for HTTPS
- `22/tcp` only from your `admin_ip_cidr`

Internal service exposure pattern:

- Jenkins, SonarQube, and Nexus UI bind to `127.0.0.1`
- Nginx proxies public traffic to those local container ports
- Nexus Docker registry is exposed on `0.0.0.0:5000`

This means the HTTP UI is protected behind Nginx/TLS, while the Docker registry remains directly reachable on its own port.

---

## 🧠 Design Strengths

- Clear separation between infrastructure and application roles
- Dynamic inventory keeps provisioning and configuration connected
- Vault-based secret handling is integrated into normal commands
- Services are isolated by VM, which makes troubleshooting simpler

---

## ⚠️ Current Design Considerations

- Cloudflare is currently assumed for DNS automation
- The Jenkins role installs `glab` from a remote shell script
- `common_base` installs Oh My Zsh via a remote shell script
- Nexus Docker registry traffic on port `5000` is not fronted by Nginx

These are not necessarily wrong, but they should be understood clearly during production hardening.
