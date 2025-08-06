
# Create ECR Repositories
resource "aws_ecr_repository" "this" {
  for_each = { for repo in var.ecr_repositories : repo.name => repo }

  name                 = each.value.name
  image_tag_mutability = each.value.image_tag_mutability

  encryption_configuration {
    encryption_type = each.value.encryption_type
    kms_key         = each.value.encryption_type == "KMS" ? each.value.kms_key_arn : null
  }

  image_scanning_configuration {
    scan_on_push = each.value.scan_on_push
  }

  tags = merge(var.common_tags, {
    Name = each.value.name
  })
}

# Create Lifecycle Policies
resource "aws_ecr_lifecycle_policy" "this" {
  for_each = { for repo in var.ecr_repositories : repo.name => repo 
              if try(repo.lifecycle_policy != null, false) }

  repository = aws_ecr_repository.this[each.key].name

  policy = jsonencode({
    rules = [{
      rulePriority = each.value.lifecycle_policy.rule_priority
      description  = each.value.lifecycle_policy.description
      selection = merge(
  {
    tagStatus   = each.value.lifecycle_policy.tag_status
    countType   = each.value.lifecycle_policy.count_type
    countNumber = each.value.lifecycle_policy.count_number
  },
  each.value.lifecycle_policy.count_unit != null ? { countUnit = each.value.lifecycle_policy.count_unit } : {},
  each.value.lifecycle_policy.tag_prefix_list != null ? { tagPrefixList = each.value.lifecycle_policy.tag_prefix_list } : {}
)
      action = {
        type = "expire"
      }
    }]
  })
}