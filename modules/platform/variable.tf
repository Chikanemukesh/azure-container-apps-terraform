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
