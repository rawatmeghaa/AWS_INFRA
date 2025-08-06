variable "ecr_repositories" {
  description = "Configuration for ECR repositories"
  type = list(object({
    name                 = string
    image_tag_mutability = string
    scan_on_push         = bool
    encryption_type      = string
    kms_key_arn          = string
    lifecycle_policy = optional(object({
      rule_priority    = number
      description      = string
      tag_status       = string
      tag_prefix_list  = optional(list(string))
      count_type       = string
      count_number     = number
      count_unit       = optional(string)
    }))
  }))
  default = []
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Owner       = "team"
    Terraform   = "true"
  }
}
