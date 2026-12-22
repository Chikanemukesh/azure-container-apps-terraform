platforms = {
  primary = {
    resource_group_name = "rg-demo-dev-01"
    location            = "centralindia"
    workspace_name      = "logs-demo-dev-01"
    environment_name    = "env-demo-dev-01"
    retention_days      = 30
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
}

services = {
  web = {
    name         = "aca-dev-web"
    platform     = "primary"
    image        = "docker.io/library/nginx:1.28-alpine"
    port         = 80
    public       = true
    min_replicas = 0
    max_replicas = 5
  }
  internal = {
    name         = "aca-dev-internal"
    platform     = "primary"
    image        = "docker.io/library/httpd:2.4-alpine"
    port         = 80
    public       = false
    min_replicas = 0
    max_replicas = 3
  }
}
