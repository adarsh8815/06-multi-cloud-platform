terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 3.0" }
  }
}

resource "azurerm_resource_group" "main" {
  name     = "${var.project}-${var.env}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_kubernetes_cluster" "main" {
  name                = "${var.project}-${var.env}-aks"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  dns_prefix          = "${var.project}-${var.env}"
  kubernetes_version  = var.k8s_version

  default_node_pool {
    name                = "system"
    node_count          = var.system_node_count
    vm_size             = var.system_vm_size
    vnet_subnet_id      = var.subnet_id
    enable_auto_scaling = true
    min_count           = 1
    max_count           = 5
    type                = "VirtualMachineScaleSets"
  }

  identity { type = "SystemAssigned" }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "calico"
    load_balancer_sku = "standard"
  }

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  }

  tags = var.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "apps" {
  name                  = "apps"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = var.app_vm_size
  enable_auto_scaling   = true
  min_count             = var.app_min_count
  max_count             = var.app_max_count
  priority              = var.env == "prod" ? "Regular" : "Spot"
  eviction_policy       = var.env == "prod" ? null : "Delete"
  tags                  = var.tags
}

resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.project}-${var.env}-law"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

variable "project"           { type = string }
variable "env"               { type = string }
variable "location"          { type = string; default = "East US" }
variable "subnet_id"         { type = string }
variable "k8s_version"       { type = string; default = "1.29" }
variable "system_node_count" { type = number; default = 2 }
variable "system_vm_size"    { type = string; default = "Standard_D2s_v3" }
variable "app_vm_size"       { type = string; default = "Standard_D4s_v3" }
variable "app_min_count"     { type = number; default = 1 }
variable "app_max_count"     { type = number; default = 10 }
variable "tags"              { type = map(string); default = {} }

output "cluster_name"     { value = azurerm_kubernetes_cluster.main.name }
output "cluster_endpoint" { value = azurerm_kubernetes_cluster.main.fqdn }
