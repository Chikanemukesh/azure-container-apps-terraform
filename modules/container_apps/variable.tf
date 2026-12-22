variable "platforms" {
  type = map(object({
    id    = string
    group = string
    tags  = map(string)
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
}
