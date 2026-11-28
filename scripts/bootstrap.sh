
#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "===================================="
echo " Enterprise Terraform Bootstrap"
echo "===================================="

echo "Step 1: Generate sandbox configuration"
bash "$ROOT_DIR/scripts/generate-config.sh"

echo "Step 2: Create agent VM"
bash "$ROOT_DIR/scripts/create-agent-vm.sh"

echo "Step 3: Configure Terraform backend"
bash "$ROOT_DIR/scripts/configure-backend.sh"

echo "===================================="
echo " Azure infrastructure bootstrap done"
echo "===================================="

echo "Next steps:"
echo "1. Configure restricted SSH access."
echo "2. Connect to the agent VM."
echo "3. Copy repository and sandbox configuration."
echo "4. Run scripts/install-tools.sh."
echo "5. Run scripts/configure-agent.sh."
