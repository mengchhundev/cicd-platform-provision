# 📚 Documentation Hub

Friendly documentation for the `automated-setup-infrastructure` project.

This project uses **Ansible** to provision **Google Cloud VMs** and deploy:

- 🛠️ Jenkins
- 🔍 SonarQube
- 📦 Nexus Repository
- 🐳 Portainer

---

## 🧭 Start Here

If you are new to the project, read the docs in this order:

1. [Project Overview](./01-project-overview.md)
2. [Setup Guide](./02-setup-guide.md)
3. [Architecture Guide](./03-architecture-guide.md)
4. [Operations Guide](./04-operations-guide.md)
5. [Virtual Workflow](./05-virtual-workflow.md)

---

## 📄 What Each Document Covers

### [01-project-overview.md](./01-project-overview.md)

Best for:
- New team members
- Interview/project presentation
- Quick understanding of the full workflow

It explains:
- 🎯 Project goal
- 🚀 Main features
- 🔄 End-to-end flow
- 🌐 Services and URLs
- 🔐 Security model

### [02-setup-guide.md](./02-setup-guide.md)

Best for:
- First-time setup
- Running the project safely
- Preparing secrets and DNS

It explains:
- ✅ Prerequisites
- 🔑 Required files and secrets
- ⚙️ Configuration steps
- ▶️ Provision and destroy commands
- 🧪 Validation checklist

### [03-architecture-guide.md](./03-architecture-guide.md)

Best for:
- Understanding repo structure
- Learning how playbooks and roles work together
- Extending the project

It explains:
- 🧱 Repository layout
- 🎭 Roles and responsibilities
- 📦 Variables and inventory
- 🔄 Provision flow by play

### [04-operations-guide.md](./04-operations-guide.md)

Best for:
- Day-to-day usage
- Maintenance and troubleshooting
- Safe updates

It explains:
- 🛠️ Common commands
- 🔁 Re-running automation
- 🔒 Vault usage
- 🧯 Troubleshooting tips
- 🧹 Teardown guidance

### [05-virtual-workflow.md](./05-virtual-workflow.md)

Best for:
- Presentation and project demo
- Fast understanding of automation stages
- Visualizing how services move from config to public HTTPS access

It explains:
- 🧭 End-to-end flow
- ☁️ Provisioning and DNS sequence
- 🖥️ Runtime service map
- 🧹 Destroy path

---

## ⚡ Quick Summary

The normal workflow is:

1. Fill in `group_vars/all/main.yml`
2. Create `group_vars/all/vault.yml` from `vault.yml.example`
3. Encrypt the vault file
4. Run `just provision`
5. Verify the HTTPS endpoints
6. Maintain or destroy with the provided commands

---

## 📌 Important Notes

- `group_vars/all/vault.yml` must stay encrypted.
- `secrets/.vault_pass.txt` is for local use only and should never be committed.
- `inventory/hosts.yml` is generated during provisioning.
- The project currently manages DNS through **Cloudflare** in the `dns-setup` role.
- By default, the Cloudflare zone is derived from `my_domain`.
