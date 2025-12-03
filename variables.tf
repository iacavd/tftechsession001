# ---------------------------------------------------------------------------
# Input variables for the demo deployment
# ---------------------------------------------------------------------------

variable "location" {
  description = "Azure region where all resources will be deployed."
  type        = string
  default     = "westeurope"
}

variable "prefix" {
  description = "Human friendly prefix used for resource naming."
  type        = string
  default     = "tfedu"
}

variable "environment" {
  description = "Environment indicator used in tags and naming (for example dev or training)."
  type        = string
  default     = "training"
}

variable "admin_username" {
  description = "Administrator username for the Windows VM."
  type        = string
  sensitive   = true
}

variable "admin_password" {
  description = "Administrator password for the Windows VM."
  type        = string
  sensitive   = true
}

variable "address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnet_prefixes" {
  description = "Address prefixes for the default subnet. Only the first entry is used in this simple demo."
  type        = list(string)
  default     = ["10.10.1.0/24"]
}

variable "vm_size" {
  description = "Azure VM size to deploy."
  type        = string
  default     = "Standard_D2as_v5"
}
