
#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CONFIG_FILE="$ROOT_DIR/config/sandbox.env"

# Check configuration file
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Configuration file not found."
    echo "Run scripts/generate-config.sh first."
    exit 1
fi

source "$CONFIG_FILE"

# Check Azure authentication
if ! az account show > /dev/null 2>&1; then
    echo "Please login using az login."
    exit 1
fi

# Set subscription if provided
if [[ -n "$AZURE_SUBSCRIPTION_ID" ]]; then
    az account set \
        --subscription "$AZURE_SUBSCRIPTION_ID"
fi

# Verify resource group
az group show \
    --name "$AZURE_RESOURCE_GROUP" \
    --output none

echo "Creating Azure DevOps agent VM..."


az vm create \
    --resource-group "$AZURE_RESOURCE_GROUP" \
    --name "$AGENT_VM_NAME" \
    --location "$AZURE_LOCATION" \
    --image Ubuntu2204 \
    --size "$AGENT_VM_SIZE" \
    --admin-username "$AGENT_ADMIN_USERNAME" \
    --generate-ssh-keys \
    --public-ip-sku Standard \
    --storage-sku Standard_LRS \
    --os-disk-size-gb 30 \
    --nsg-rule NONE \
    --output table


# Retrieve public IP
PUBLIC_IP=$(az vm show \
    --resource-group "$AZURE_RESOURCE_GROUP" \
    --name "$AGENT_VM_NAME" \
    --show-details \
    --query publicIps \
    --output tsv)

echo "Agent VM created successfully."
echo "Public IP: $PUBLIC_IP"
echo "SSH username: $AGENT_ADMIN_USERNAME"
echo "Configure restricted SSH access before connecting."

