resource "azurerm_resource_group" "this" {
  for_each = var.platforms
  name     = each.value.resource_group_name
  location = each.value.location
  tags     = each.value.tags
}

resource "azurerm_log_analytics_workspace" "this" {
  for_each            = var.platforms
  name                = each.value.workspace_name
  resource_group_name = azurerm_resource_group.this[each.key].name
  location            = azurerm_resource_group.this[each.key].location
  sku                 = "PerGB2018"
  retention_in_days   = each.value.retention_days
  tags                = each.value.tags
}

resource "azurerm_container_app_environment" "this" {
  for_each                   = var.platforms
  name                       = each.value.environment_name
  resource_group_name        = azurerm_resource_group.this[each.key].name
  location                   = azurerm_resource_group.this[each.key].location
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this[each.key].id
  tags                       = each.value.tags
}

output "environments" {
  value = { for key, env in azurerm_container_app_environment.this : key => {
    id    = env.id
    group = azurerm_resource_group.this[key].name
  } }
}
