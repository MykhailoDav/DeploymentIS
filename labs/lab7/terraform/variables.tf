variable "subscription_id" {
  description = "ID підписки Azure"
  type        = string
}

variable "location" {
  description = "Регіон Azure"
  type        = string
  default     = "polandcentral"
}

variable "prefix" {
  description = "Префікс для назв ресурсів"
  type        = string
  default     = "lab7"
}

variable "vm_size" {
  description = "Розмір віртуальної машини"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/azure_lab7.pub"
}