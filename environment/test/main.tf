module "platform" {
  source    = "../../modules/platform"
  platforms = var.platforms
}

module "service" {
  source         = "../../modules/service"
  for_each       = var.services
  name           = each.value.name
  group          = module.platform.environments[each.value.platform].group
  environment_id = module.platform.environments[each.value.platform].id
  service        = each.value
  minimum        = each.value.min_replicas
  tags           = var.platforms[each.value.platform].tags
}

output "public_url" {
  value = one([for key, app in var.services : module.service[key].url if app.public])
}
