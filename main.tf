variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Choose dev or prod."
  }
}
variable "location" {
  type    = string
  default = "centralindia"
}
variable "services" {
  type = map(object({
    image        = string
    port         = number
    public       = optional(bool, false)
    max_replicas = number
  }))
  validation {
    condition = length([for s in values(var.services) : s if s.public]) == 1 && alltrue([for name, s in var.services :
      can(regex("^[a-z][a-z0-9]{1,12}$", name)) && s.port >= 1 && s.port <= 65535 && floor(s.port) == s.port &&
      s.max_replicas >= 2 && s.max_replicas <= 10 && floor(s.max_replicas) == s.max_replicas &&
      can(regex("(:[a-zA-Z0-9_.-]+|@sha256:[a-f0-9]{64})$", s.image)) && !endswith(s.image, ":latest")
    ])
    error_message = "Use exactly one public service, short lowercase alphanumeric names, versioned images, valid TCP ports and 2-10 max replicas."
  }
}
locals {
  prefix = "aca-${var.environment}"
  tags   = { environment = var.environment, managed_by = "terraform", project = "container-apps" }
}
resource "azurerm_resource_group" "platform" {
  name     = "rg-${local.prefix}"
  location = var.location
  tags     = local.tags
}
resource "azurerm_log_analytics_workspace" "logs" {
  name                = "logs-${local.prefix}"
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}
resource "azurerm_container_app_environment" "platform" {
  name                       = "env-${local.prefix}"
  location                   = azurerm_resource_group.platform.location
  resource_group_name        = azurerm_resource_group.platform.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.logs.id
  tags                       = local.tags
}
module "service" {
  source         = "./modules/service"
  for_each       = var.services
  name           = "${local.prefix}-${each.key}"
  group          = azurerm_resource_group.platform.name
  environment_id = azurerm_container_app_environment.platform.id
  service        = each.value
  minimum        = var.environment == "prod" ? 2 : 0
  tags           = local.tags
}
output "public_url" {
  value = one([for k, s in var.services : module.service[k].url if s.public])
}
output "replica_limits" {
  value = { for k, m in module.service : k => m.limits }
}
