environment = "prod"
services = {
  web      = { image = "docker.io/library/nginx:1.28-alpine", port = 80, public = true, max_replicas = 5 }
  internal = { image = "docker.io/library/httpd:2.4-alpine", port = 80, max_replicas = 3 }
}
