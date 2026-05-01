#!/usr/bin/env bash
set -euo pipefail

# Install base tools (Ubuntu WSL)
sudo apt update
sudo apt install -y curl git unzip python3-pip apt-transport-https ca-certificates gnupg lsb-release software-properties-common

# Terraform
if ! command -v terraform >/dev/null 2>&1; then
  curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
  sudo apt update && sudo apt install -y terraform
fi

# Ansible
if ! command -v ansible >/dev/null 2>&1; then
  sudo apt install -y ansible
fi

# kubectl
if ! command -v kubectl >/dev/null 2>&1; then
  curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
  rm -f kubectl
fi

# AWS CLI
if ! command -v aws >/dev/null 2>&1; then
  pip install awscli --break-system-packages
fi

# Ansible K8s collection
ansible-galaxy collection install kubernetes.core

echo "Setup termine. Lance ensuite: aws configure"