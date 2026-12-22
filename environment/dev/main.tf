module "platform" {
  source    = "../../modules/platform"
  platforms = var.platforms
}

locals {
  platforms = { for key, env in module.platform.environments : key => {
    id    = env.id
    group = env.group
    tags  = var.platforms[key].tags
  } }
}

module "service" {
  source    = "../../modules/container_apps"
  services  = var.services
  platforms = local.platforms
}

output "public_url" {
  value = one([for key, app in var.services : module.service.apps[key].url if app.public])
}

# Preserve the two original demo instances when upgrading existing state.
moved {
  from = module.service["web"].azurerm_container_app.app
  to   = module.service.azurerm_container_app.app["web"]
}

moved {
  from = module.service["internal"].azurerm_container_app.app
  to   = module.service.azurerm_container_app.app["internal"]
}
