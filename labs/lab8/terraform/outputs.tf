output "public_ips" {
  description = "Публічні IP-адреси ВМ"
  value       = { for name, pip in azurerm_public_ip.pip : name => pip.ip_address }
}

output "private_ips" {
  description = "Приватні IP-адреси ВМ у підмережі"
  value       = { for name, nic in azurerm_network_interface.nic : name => nic.private_ip_address }
}