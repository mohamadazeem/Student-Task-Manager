variable "resource_group_name" {
  description = "Resource group for Student Task Manager"
  type        = string
  default     = "rg-student-task-manager"
}

variable "location" {
  description = "Existing resource group region"
  type        = string
  default     = "southeastasia"
}

variable "deployment_location" {
  description = "Azure infrastructure deployment region"
  type        = string
  default     = "eastasia"
}

variable "project_name" {
  type    = string
  default = "student-task-manager"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "vm_size" {
  type    = string
  default = "Standard_B2als_v2"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/student-task-azure.pub"
}

variable "allowed_ssh_cidr" {
  description = "Authorized public IPv4 address in CIDR format"
  type        = string
}
