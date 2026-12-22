variable "name" { type = string }
variable "group" { type = string }
variable "environment_id" { type = string }
variable "minimum" { type = number }
variable "tags" { type = map(string) }
variable "service" {
  type = object({ image = string, port = number, public = bool, max_replicas = number })
}
resource "azurerm_container_app" "app" {
  name                         = var.name
  resource_group_name          = var.group
  container_app_environment_id = var.environment_id
  revision_mode                = "Single"
  tags                         = var.tags
  identity { type = "SystemAssigned" }
  ingress {
    external_enabled           = var.service.public
    allow_insecure_connections = false
    target_port                = var.service.port
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
  template {
    min_replicas = var.minimum
    max_replicas = var.service.max_replicas
    http_scale_rule {
      name                = "requests"
      concurrent_requests = "20"
    }
    container {
      name   = var.name
      image  = var.service.image
      cpu    = 0.25
      memory = "0.5Gi"
      readiness_probe {
        transport        = "HTTP"
        path             = "/"
        port             = var.service.port
        interval_seconds = 10
      }
    }
  }
}
output "url" { value = "https://${azurerm_container_app.app.ingress[0].fqdn}" }
output "limits" {
  value = { min = azurerm_container_app.app.template[0].min_replicas, max = azurerm_container_app.app.template[0].max_replicas }
}
