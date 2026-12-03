output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "resource_group_location" {
  value = azurerm_resource_group.main.location
}

output "resource_group_id" {
  value = azurerm_resource_group.main.id
}

output "deployment_location" {
  value = var.deployment_location
}

output "public_ip_address" {
  value = azurerm_public_ip.main.ip_address
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/student-task-azure ${var.admin_username}@${azurerm_public_ip.main.ip_address}"
}

output "application_url" {
  value = "http://${azurerm_public_ip.main.ip_address}:3000"
}