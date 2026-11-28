
locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# Virtual Network

resource "azurerm_virtual_network" "this" {
  name                = "${local.name_prefix}-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space

  tags = local.common_tags
}

# Subnets

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = "${local.name_prefix}-${each.key}-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = each.value.address_prefixes
}

# Network Security Groups

resource "azurerm_network_security_group" "this" {
  for_each = var.subnets

  name                = "${local.name_prefix}-${each.key}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = local.common_tags
}

# Associate NSGs with subnets

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnets

  subnet_id = azurerm_subnet.this[each.key].id

  network_security_group_id = (
    azurerm_network_security_group.this[each.key].id
  )
}

