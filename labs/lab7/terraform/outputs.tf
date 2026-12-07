output "public_ip" {
  description = "Публічна IP-адреса VM"
  value       = azurerm_public_ip.pip.ip_address
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/azure_lab7 ${var.admin_username}@${azurerm_public_ip.pip.ip_address}"
}

output "web_url" {
  value = "http://${azurerm_public_ip.pip.ip_address}"
}