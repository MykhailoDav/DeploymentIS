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
  default     = "lab8"
}

variable "vm_names" {
  description = "Імена ВМ: балансувальник і два вебсервери"
  type        = set(string)
  default     = ["lb01", "app01", "app02"]
}

variable "vm_size" {
  description = "Розмір віртуальних машин"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/ansible_lab8.pub"
}