set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

vault_password_args := env_var_or_default("ANSIBLE_VAULT_PASSWORD_ARGS", "--vault-password-file secrets/.vault_pass.txt")

# Install required Ansible collections and Python dependencies before running any playbooks.
requirements-install:
	ansible-galaxy collection install -r requirements.yml
	sudo apt-get install -y python3-google-auth

# Create and encrypt the secrets vault used by the playbooks.
vault-create:
	ansible-vault create group_vars/all/vault.yml {{ vault_password_args }}

# Edit the encrypted secrets vault after it has been created.
vault-edit:
	ansible-vault edit group_vars/all/vault.yml {{ vault_password_args }}

# Inspect the encrypted vault contents without modifying them.
vault-view:
	ansible-vault view group_vars/all/vault.yml {{ vault_password_args }}

# Provision the GCP infrastructure and deploy all configured services.
provision:
	ansible-playbook playbooks/provision.yml {{ vault_password_args }}

# Destroy the provisioned infrastructure after explicit confirmation.
destroy:
	ansible-playbook playbooks/destroy.yml -e confirm_destroy=true {{ vault_password_args }}
