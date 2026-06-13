# ============================================================================
# Terraform Configuration
# ============================================================================
# Tell Terraform which providers (AWS, Azure, etc) and versions we use

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  required_version = ">= 1.0"
}

# ============================================================================
# Azure Provider Configuration
# ============================================================================
# Tells Terraform how to connect to Azure
# Automatically uses "az login" credentials

provider "azurerm" {
  features {}
}

provider "random" {}

# ============================================================================
# Data Source: Get Current Azure Account
# ============================================================================
# Reads information about the Azure account you're logged in with
# We use this to populate some resource IDs automatically

data "azurerm_client_config" "current" {}

# ============================================================================
# RESOURCE 1: Resource Group
# ============================================================================
# Container for all resources
# In Azure, everything must belong to a resource group

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = var.tags
}

# ============================================================================
# RESOURCE 2: Random Password Generator
# ============================================================================
# WHY? Database password should be:
# - Random (not predictable)
# - Long (security)
# - Complex (special characters)
#
# Terraform's random provider generates this

resource "random_password" "db_password" {
  length  = 20
  special = true
  
  # Override special characters to avoid database issues
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# ============================================================================
# RESOURCE 3: Container Registry (Azure ACR)
# ============================================================================
# WHERE: Docker images are stored
# WHY: CI/CD pushes images here, AKS pulls from here
# WHEN: Before creating AKS cluster

resource "azurerm_container_registry" "main" {
  name                = "${var.app_name}registry${random_integer.suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"  # Free tier
  
  # Enable admin credentials (for CI/CD to push)
  admin_enabled = true

  tags = var.tags
}

# ============================================================================
# RESOURCE 4: Generate Unique Suffix
# ============================================================================
# Azure requires globally unique names
# We add a random suffix to make them unique
# This runs once and keeps same value

resource "random_integer" "suffix" {
  min = 10000
  max = 99999
}

# ============================================================================
# RESOURCE 5: PostgreSQL Database
# ============================================================================
# Cloud database that app will connect to
# We use "Flexible Server" = cheaper, good for dev

resource "azurerm_postgresql_flexible_server" "main" {
  # Unique name (with random suffix)
  name                   = "${var.app_name}-db-${random_integer.suffix.result}"
  
  resource_group_name    = azurerm_resource_group.main.name
  location               = azurerm_resource_group.main.location
  
  # Tier and size
  sku_name   = "B_Standard_B1ms"  # Small, cheap tier for dev
  version    = "13"                # PostgreSQL version 13
  
  # Storage (32GB for dev)
  storage_mb = 32768
  
  # Admin account
  administrator_login    = var.db_username
  administrator_password = random_password.db_password.result
  
  # Backups (minimum for dev)
  backup_retention_days = 7
  zone = "1"
  
  # High availability (disabled for dev to save money)

  tags = var.tags
}

# ============================================================================
# RESOURCE 6: PostgreSQL Firewall Rule
# ============================================================================
# Allow connections to database
# In production, this would be restricted
# For dev/learning, we allow all Azure IPs

resource "azurerm_postgresql_flexible_server_firewall_rule" "allow_azure" {
  name                = "AllowAllAzureIps"
  server_id           = azurerm_postgresql_flexible_server.main.id
  
  # Allow all Azure services
  start_ip_address    = "0.0.0.0"
  end_ip_address      = "255.255.255.255"
}

# Later, we'll restrict this when AKS is created
# ============================================================================
# RESOURCE: Azure Kubernetes Service (AKS) Cluster
# ============================================================================
# This creates the Kubernetes cluster where your app will run

resource "azurerm_kubernetes_cluster" "main" {
  name                = "${var.app_name}-aks"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = "${var.app_name}-aks"
  kubernetes_version  = "1.35.4"

  # Default node pool (initial nodes)
  default_node_pool {
    name       = "default"
    node_count = 3                    # 3 nodes (servers)
    vm_size    = "Standard_B2s_v2"       # Small, cheap machine type

    # Taints and labels for workload separation
    os_disk_size_gb = 30
  }

  # Identity for the cluster (for Azure integrations)
  identity {
    type = "SystemAssigned"
  }

  # Network plugin
  network_profile {
    network_plugin = "azure"
    network_policy = "azure"
  }

  # RBAC (role-based access control)
  role_based_access_control_enabled = true

  # Enable monitoring
  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  }

  tags = var.tags

  depends_on = [
    azurerm_resource_group.main
  ]
}

# ============================================================================
# RESOURCE: Log Analytics Workspace (for monitoring)
# ============================================================================
# Collects logs and metrics from AKS cluster

resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.app_name}-law"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}

# ============================================================================
# RESOURCE: Container Registry Integration with AKS
# ============================================================================
# Allow AKS to pull images from Container Registry

resource "azurerm_role_assignment" "acr_pull" {
  scope              = azurerm_container_registry.main.id
  role_definition_name = "AcrPull"
  principal_id       = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
}