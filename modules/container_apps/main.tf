resource "azurerm_container_app" "app" {
  for_each                     = var.services
  name                         = each.value.name
  resource_group_name          = var.platforms[each.value.platform].group
  container_app_environment_id = var.platforms[each.value.platform].id
  revision_mode                = "Single"
  tags                         = var.platforms[each.value.platform].tags
  identity { type = "SystemAssigned" }
  ingress {
    external_enabled           = each.value.public
    allow_insecure_connections = false
    target_port                = each.value.port
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
  template {
    min_replicas = each.value.min_replicas
    max_replicas = each.value.max_replicas
    http_scale_rule {
      name                = "requests"
      concurrent_requests = "20"
    }
    container {
      name   = each.value.name
      image  = each.value.image
      cpu    = 0.25
      memory = "0.5Gi"
      readiness_probe {
        transport        = "HTTP"
        path             = "/"
        port             = each.value.port
        interval_seconds = 10
      }
    }
  }
}

output "apps" {
  value = { for key, app in azurerm_container_app.app : key => {
    url = "https://${app.ingress[0].fqdn}"
  } }
}
