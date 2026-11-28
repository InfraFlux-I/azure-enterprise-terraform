
#!/usr/bin/env bash

set -euo pipefail

# Identify repository root directory
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CONFIG_FILE="$ROOT_DIR/config/sandbox.env"

# Validate configuration file
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: sandbox.env not found."
    exit 1
fi

# Load sandbox configuration
source "$CONFIG_FILE"

AZDO_URL="https://dev.azure.com/${AZDO_ORG}"
AGENT_DIR="$HOME/azdo-agent"

# Prevent running as root
if [[ "$EUID" -eq 0 ]]; then
    echo "ERROR: Run this script as a non-root user."
    exit 1
fi

# Check existing agent configuration
if [[ -f "$AGENT_DIR/.agent" ]]; then
    echo "Agent is already configured."
    exit 0
fi

echo "======================================"
echo "Azure DevOps Agent Configuration"
echo "======================================"
echo "Organization : $AZDO_URL"
echo "Agent Pool   : $AGENT_POOL"
echo "Agent Name   : $AGENT_NAME"
echo "Directory    : $AGENT_DIR"
echo "======================================"

# Read PAT securely
read -rsp "Enter Azure DevOps PAT: " AZDO_PAT
echo

if [[ -z "$AZDO_PAT" ]]; then
    echo "ERROR: PAT cannot be empty."
    exit 1
fi

# Retrieve latest agent version
echo "Fetching latest agent version..."

AGENT_VERSION=$(curl -fsSL \
    https://api.github.com/repos/microsoft/azure-pipelines-agent/releases/latest \
    | jq -er '.tag_name | ltrimstr("v")')

AGENT_PACKAGE="vsts-agent-linux-x64-${AGENT_VERSION}.tar.gz"

DOWNLOAD_URL="https://download.agent.dev.azure.com/agent/${AGENT_VERSION}/${AGENT_PACKAGE}"

echo "Agent version: $AGENT_VERSION"

# Create agent directory
mkdir -p "$AGENT_DIR"

cd "$AGENT_DIR"

# Download agent
echo "Downloading Azure DevOps agent..."

curl -fSL "$DOWNLOAD_URL" -o "$AGENT_PACKAGE"

# Extract agent
echo "Extracting agent package..."

tar -xzf "$AGENT_PACKAGE"

# Install dependencies
echo "Installing agent dependencies..."

sudo ./bin/installdependencies.sh

# Register agent
echo "Registering Azure DevOps agent..."

VSTS_AGENT_INPUT_TOKEN="$AZDO_PAT" ./config.sh \
    --unattended \
    --url "$AZDO_URL" \
    --auth pat \
    --pool "$AGENT_POOL" \
    --agent "$AGENT_NAME" \
    --work "_work" \
    --acceptTeeEula

# Remove PAT from shell variable
unset AZDO_PAT

# Install agent as a service
echo "Installing agent service..."

sudo ./svc.sh install

# Start agent service
echo "Starting agent service..."

sudo ./svc.sh start

# Verify service
sudo ./svc.sh status

# Remove downloaded archive
rm -f "$AGENT_PACKAGE"

echo "======================================"
echo "Agent configured successfully!"
echo "Agent Name: $AGENT_NAME"
echo "Agent Pool: $AGENT_POOL"
echo "======================================"
