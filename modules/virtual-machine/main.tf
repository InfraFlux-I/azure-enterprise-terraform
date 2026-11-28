
locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# Optional public IP addresses

resource "azurerm_public_ip" "this" {
  for_each = {
    for key, vm in var.virtual_machines :
    key => vm if vm.enable_public_ip
  }

  name                = "${local.name_prefix}-${each.key}-pip"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags
}

# Network interfaces

resource "azurerm_network_interface" "this" {
  for_each = var.virtual_machines

  name                = "${local.name_prefix}-${each.key}-nic"
  resource_group_name = var.resource_group_name
  location            = var.location

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_ids[each.value.subnet_key]
    private_ip_address_allocation = "Dynamic"

    public_ip_address_id = each.value.enable_public_ip ? azurerm_public_ip.this[each.key].id : null
  }

  tags = local.common_tags
}

# Linux virtual machines

resource "azurerm_linux_virtual_machine" "this" {
  for_each = var.virtual_machines

  name                = "${local.name_prefix}-${each.key}"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = each.value.size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.this[each.key].id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "${local.name_prefix}-${each.key}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = each.value.storage_account_type
    disk_size_gb         = each.value.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

