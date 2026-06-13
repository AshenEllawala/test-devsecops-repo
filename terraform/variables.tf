variable "environment" {
  type        = string
  description = "The deployment environment (e.g., dev, staging, prod)"
  default     = "dev"
}

variable "location" {
  type        = string
  description = "The Azure region to deploy resources in"
  default     = "East Asia "
}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group to create"
  default     = "myapp-rg"
}

variable "app_name" {
  type        = string
  description = "The name of the Azure App Service"
  default     = "myapp"
}

variable "db_username" {
  type        = string
  default     = "appuser"
  description = "Database admin username"
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "Database admin password (generated if not provided)"
  default     = ""
}

variable "tags" {
  type = map(string)
  default = {
    Environment = "dev"
    Project     = "myapp"
    ManagedBy   = "terraform"
  }
  description = "Common tags for all resources"
}



