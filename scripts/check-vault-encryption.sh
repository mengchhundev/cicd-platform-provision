#!/usr/bin/env bash
set -euo pipefail

files=()
if [ "$#" -gt 0 ]; then
  files=("$@")
else
  while IFS= read -r file; do
    files+=("$file")
  done < <(git ls-files | grep -E '(^|/)vault\.yml$' || true)
fi

if [ "${#files[@]}" -eq 0 ]; then
  exit 0
fi

failed=0
for file in "${files[@]}"; do
  [ -f "$file" ] || continue
  case "$file" in
    *.example)
      continue
      ;;
  esac

  if ! grep -q '^\$ANSIBLE_VAULT;' "$file"; then
    echo "ERROR: $file is not Ansible Vault encrypted."
    echo "Run: ansible-vault encrypt $file"
    failed=1
  fi
done

if [ "$failed" -ne 0 ]; then
  exit 1
fi
