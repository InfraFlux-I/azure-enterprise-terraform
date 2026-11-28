#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$ROOT_DIR/config/sandbox.env"

if [[ -n "$AZURE_SUBSCRIPTION_ID" ]]; then
    az account set \
        --subscription "$AZURE_SUBSCRIPTION_ID"
fi

echo "Creating Terraform backend storage..."

az storage account create \
    --name "$TF_STORAGE_ACCOUNT" \
    --resource-group "$AZURE_RESOURCE_GROUP" \
    --location "$AZURE_LOCATION" \
    --sku "$TF_STORAGE_SKU" \
    --kind StorageV2 \
    --min-tls-version TLS1_2 \
    --allow-blob-public-access false \
    --https-only true \
    --output none

echo "Creating Terraform state container..."

az storage container create \
    --name "$TF_CONTAINER" \
    --account-name "$TF_STORAGE_ACCOUNT" \
    --auth-mode login \
    --output none

echo "Enabling state protection..."

az storage account blob-service-properties update \
    --account-name "$TF_STORAGE_ACCOUNT" \
    --resource-group "$AZURE_RESOURCE_GROUP" \
    --enable-versioning true \
    --enable-delete-retention true \
    --delete-retention-days 7 \
    --output none

echo "Terraform backend created successfully."

echo "Resource Group: $AZURE_RESOURCE_GROUP"
echo "Storage Account: $TF_STORAGE_ACCOUNT"
echo "Container: $TF_CONTAINER"
