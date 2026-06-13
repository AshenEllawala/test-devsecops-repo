# ============================================================================
# Terraform Outputs
# Information displayed after terraform apply
# ============================================================================

output "resource_group_name" {
  value       = azurerm_resource_group.main.name
  description = "Name of the resource group"
}

output "registry_login_server" {
  value       = azurerm_container_registry.main.login_server
  description = "Container Registry login server URL"
}

output "registry_username" {
  value       = azurerm_container_registry.main.admin_username
  description = "Container Registry username"
}

output "registry_password" {
  value       = azurerm_container_registry.main.admin_password
  sensitive   = true
  description = "Container Registry password"
}

output "database_host" {
  value       = azurerm_postgresql_flexible_server.main.fqdn
  description = "PostgreSQL database hostname"
}

output "database_user" {
  value       = var.db_username
  description = "Database username"
}

output "database_password" {
  value       = random_password.db_password.result
  sensitive   = true
  description = "Database password (generated)"
}

# ============================================================================
# OUTPUTS
# ============================================================================
# These print important information after creation

output "aks_cluster_name" {
  value       = azurerm_kubernetes_cluster.main.name
  description = "AKS cluster name"
}

output "aks_cluster_id" {
  value       = azurerm_kubernetes_cluster.main.id
  description = "AKS cluster ID"
}

output "kube_config" {
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
  description = "Kubernetes config for kubectl"
}

output "container_registry_name" {
  value       = azurerm_container_registry.main.name
  description = "Container Registry name"
}

output "container_registry_login_server" {
  value       = azurerm_container_registry.main.login_server
  description = "Container Registry login server"
}

output "postgresql_fqdn" {
  value       = azurerm_postgresql_flexible_server.main.fqdn
  description = "PostgreSQL server FQDN"
}

output "db_password" {
  value       = random_password.db_password.result
  sensitive   = true
  description = "Database password (save this!)"
}