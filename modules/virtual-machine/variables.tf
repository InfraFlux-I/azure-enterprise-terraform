
variable "project_name" {
  description = "Project naming prefix"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "resource_group_name" {
  description = "Azure resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "admin_username" {
  description = "VM administrator username"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for authentication"
  type        = string
}

variable "subnet_ids" {
  description = "Map of available subnet IDs"
  type        = map(string)
}

variable "virtual_machines" {
  description = "Virtual machine configurations"

  type = map(object({
    size                 = string
    subnet_key           = string
    os_disk_size_gb      = optional(number, 30)
    storage_account_type = optional(string, "Standard_LRS")
    enable_public_ip     = optional(bool, false)
  }))
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

