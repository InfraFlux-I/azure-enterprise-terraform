
#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

read -rp "Enter Azure DevOps project name: " AZDO_PROJECT

if [[ ! "$AZDO_PROJECT" =~ ^kk-devops-main-([a-f0-9]{16})$ ]]; then
    echo "Invalid KodeKloud project name"
    exit 1
fi

SANDBOX_ID="${BASH_REMATCH[1]}"

SERVICE_CONNECTION="kk-azure-main-${SANDBOX_ID}"
AZURE_RESOURCE_GROUP="kml_rg_main-${SANDBOX_ID}"
TF_STORAGE_ACCOUNT="tfstate${SANDBOX_ID}"

cat > "$ROOT_DIR/config/sandbox.env" <<EOF
AZDO_ORG="kodekloudprdazdevopsorg"
AZDO_PROJECT="${AZDO_PROJECT}"
SERVICE_CONNECTION="${SERVICE_CONNECTION}"

AZURE_SUBSCRIPTION_ID=""
AZURE_RESOURCE_GROUP="${AZURE_RESOURCE_GROUP}"
AZURE_LOCATION="eastus"

PROJECT_NAME="enterprise"

AGENT_POOL="VM"
AGENT_NAME="devops-agent-01"
AGENT_VM_NAME="devops-agent-vm"
AGENT_VM_SIZE="Standard_B2s"
AGENT_ADMIN_USERNAME="azureuser"

TF_STORAGE_ACCOUNT="${TF_STORAGE_ACCOUNT}"
TF_CONTAINER="tfstate"
TF_STORAGE_SKU="Standard_LRS"
EOF

echo "Sandbox configuration generated successfully."

cat "$ROOT_DIR/config/sandbox.env"

