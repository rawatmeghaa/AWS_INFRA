variable "origin" {
  type = object({
    domain_name = string
    origin_id   = string
    origin_type = string
  })
}
