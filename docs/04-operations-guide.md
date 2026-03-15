# 🛠️ Operations Guide

## ▶️ Common Commands

### Provision everything

```bash
just provision
```

### Destroy everything

```bash
just destroy
```

### Create the vault file

```bash
just vault-create
```

### Edit the encrypted vault

```bash
just vault-edit
```

### View the encrypted vault content

```bash
just vault-view
```

---

## 🔁 Safe Re-Runs

This project is built around Ansible, so re-running the playbook is the normal way to apply changes.

Examples:

- Change VM-independent configuration in `group_vars/all/main.yml`
- Update secrets in `group_vars/all/vault.yml`
- Adjust role logic under `roles/`
- Run `just provision` again

Expected behavior:

- Existing resources should be reconciled toward the declared state
- Containers may restart if configuration changes
- Nginx and SSH services may reload when relevant files change

---

## 🔒 Working With Secrets

Sensitive values live in:

- `group_vars/all/vault.yml`

Local vault password file:

- `secrets/.vault_pass.txt`

Recommended operational rules:

- Keep the vault password file only on trusted machines
- Never commit decrypted secrets
- Rotate service passwords when sharing environments
- Use strong values for Jenkins, Nexus, and SonarQube admin credentials

---

## 🌍 DNS Operations

The project currently automates DNS through **Cloudflare**.

Required secret:

- `vault_cloudflare_api_token`

Expected behavior:

- A records are created for each service domain
- Optional Portainer records are created if enabled

If DNS does not update:

- Check that the zone matches `my_domain`
- Confirm the API token has DNS edit permissions
- Verify the VM public IPs were created successfully

---

## 🔐 HTTPS and Certificate Operations

The `nginx_certbot` role:

- Installs Nginx
- Requests certificates with Certbot
- Enables the `certbot.timer`
- Runs a dry-run renewal test

If certificates fail:

- Confirm DNS already points to the VM public IP
- Confirm ports `80` and `443` are reachable
- Confirm the domain names are correct in `gcp_instances`
- Check `/etc/letsencrypt/live/<domain>/`

---

## 🧪 Verification Commands

Run these checks on the target VM when troubleshooting:

```bash
sudo docker ps
sudo systemctl status nginx
sudo systemctl status docker
sudo ufw status
sudo certbot renew --dry-run
```

Useful logs:

```bash
sudo docker logs jenkins
sudo docker logs sonarqube
sudo docker logs sonarqube-postgres
sudo docker logs nexus
sudo docker logs portainer
```

---

## 🧯 Troubleshooting Guide

### Problem: SSH cannot connect

Check:

- Your current public IP matches `admin_ip_cidr`
- The SSH public key path in vault is correct
- The VM was created with the correct metadata key

### Problem: Playbook fails at DNS setup

Check:

- `vault_cloudflare_api_token` is present
- The Cloudflare zone is correct
- DNS role variables are populated correctly

### Problem: HTTPS certificate is not issued

Check:

- DNS propagation completed
- Nginx is running
- Ports `80` and `443` are open in both GCP and UFW

### Problem: Jenkins/SonarQube/Nexus page does not load

Check:

- The container is running
- Nginx config exists for the service
- The service port matches the container bind
- Reverse proxy configuration is present and reloaded

### Problem: SonarQube starts slowly or fails

Check:

- `vm.max_map_count` is applied
- PostgreSQL container is healthy
- Docker volumes were created correctly

### Problem: Nexus Docker registry is unreachable

Check:

- Port `5000` is reachable externally
- The repository was created inside Nexus after deployment
- Docker client login targets `nexus.<domain>:5000`

---

## 📦 Service-Specific Notes

### Jenkins

- Runs with persistent Docker volume `jenkins_home`
- Setup wizard is disabled through `JAVA_OPTS`
- Host installs `ansible` and `glab`

### SonarQube

- Uses PostgreSQL in a separate container
- Stores data in named Docker volumes
- Depends on higher `vm.max_map_count`

### Nexus

- Stores data in `nexus_data`
- Exposes UI through Nginx and registry through port `5000`
- Requires manual repository bootstrap after deployment

### Portainer

- Runs on every VM
- Uses Docker socket access
- Can optionally receive its own DNS record and certificate

---

## 🧹 Teardown Safety

Destroy is intentionally protected by:

- `confirm_destroy=true`

The `just destroy` command already passes this flag.

Always verify:

- You are targeting the correct GCP project
- The vault file points to the correct credentials
- No active data needs to be preserved before teardown
