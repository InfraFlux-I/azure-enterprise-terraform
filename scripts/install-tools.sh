
#!/usr/bin/env bash

set -euo pipefail

echo "Updating packages..."

sudo apt-get update

sudo apt-get install -y \
    curl \
    wget \
    unzip \
    git \
    jq \
    gnupg \
    ca-certificates \
    lsb-release

# Install Azure CLI
if ! command -v az >/dev/null 2>&1; then
    echo "Installing Azure CLI..."
    curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
fi

# Install Terraform
if ! command -v terraform >/dev/null 2>&1; then

    echo "Installing Terraform..."

    wget -O- https://apt.releases.hashicorp.com/gpg \
        | sudo gpg --dearmor --yes \
        -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
        | sudo tee /etc/apt/sources.list.d/hashicorp.list

    sudo apt-get update
    sudo apt-get install -y terraform
fi

echo "Verifying installed tools..."

az version
terraform version
git --version
jq --version

echo "Tool installation completed."

