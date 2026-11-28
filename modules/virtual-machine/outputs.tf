
output "vm_ids" {
  description = "Map of virtual machine IDs"

  value = {
    for key, vm in azurerm_linux_virtual_machine.this :
    key => vm.id
  }
}

output "private_ip_addresses" {
  description = "Map of VM private IP addresses"

  value = {
    for key, nic in azurerm_network_interface.this :
    key => nic.private_ip_address
  }
}

output "public_ip_addresses" {
  description = "Map of enabled public IP addresses"

  value = {
    for key, pip in azurerm_public_ip.this :
    key => pip.ip_address
  }
}

output "principal_ids" {
  description = "Managed identity principal IDs"

  value = {
    for key, vm in azurerm_linux_virtual_machine.this :
    key => vm.identity[0].principal_id
  }
}

