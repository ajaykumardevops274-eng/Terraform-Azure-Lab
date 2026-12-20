variable "subscription_id" {
  type = string
  description = "Azure subscription ID, supplied through TF_VAR_subscription_id."
}
variable "location" {
  type = string
  default = "centralindia"
}
variable "prefix" {
  type = string
  default = "escp-lab"
  validation {
    condition = can(regex("^[a-z0-9-]{3,18}$", var.prefix))
    error_message = "prefix must be 3-18 lowercase alphanumeric/hyphen characters."
  }
}
variable "admin_object_id" {
  type = string
  description = "Optional Entra principal object ID to assign Key Vault Secrets Officer role."
  default = null
}
