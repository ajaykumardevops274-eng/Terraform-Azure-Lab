variable "subscription_id" {
  description = "Target Azure subscription ID. Supply via TF_VAR_subscription_id."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment must be dev, qa, or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralindia"
}

variable "address_space" {
  description = "VNet address space."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Subnet address prefixes."
  type        = list(string)
}
