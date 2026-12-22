variable "platforms" {
  type = map(object({
    resource_group_name = string
    location            = string
    workspace_name      = string
    environment_name    = string
    retention_days      = optional(number, 30)
    tags                = map(string)
  }))
}

variable "services" {
  type = map(object({
    name         = string
    platform     = string
    image        = string
    port         = number
    public       = optional(bool, false)
    min_replicas = optional(number, 0)
    max_replicas = number
  }))
  validation {
    condition = length([for app in values(var.services) : app if app.public]) == 1 && alltrue([
      for app in values(var.services) : contains(keys(var.platforms), app.platform) &&
      app.min_replicas >= 0 && app.min_replicas <= app.max_replicas && app.max_replicas >= 1 &&
      app.port > 0 && app.port <= 65535 && !endswith(app.image, ":latest")
    ])
    error_message = "Check the platform keys, replica limits, image versions and ports. Expose exactly one public app."
  }
}
