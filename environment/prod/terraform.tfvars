platforms = {
  primary = {
    resource_group_name = "rg-demo-prod-01"
    location            = "centralindia"
    workspace_name      = "logs-demo-prod-01"
    environment_name    = "env-demo-prod-01"
    retention_days      = 30
    tags = {
      environment = "prod"
      managed_by  = "terraform"
    }
  }
}

services = {
  web = {
    name         = "aca-prod-web"
    platform     = "primary"
    image        = "docker.io/library/nginx:1.28-alpine"
    port         = 80
    public       = true
    min_replicas = 2
    max_replicas = 5
  }
  internal = {
    name         = "aca-prod-internal"
    platform     = "primary"
    image        = "docker.io/library/httpd:2.4-alpine"
    port         = 80
    public       = false
    min_replicas = 2
    max_replicas = 3
  }
}
