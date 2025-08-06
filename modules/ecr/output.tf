output "ecr_repository_urls" {
  description = "Map of ECR repository names to their repository URLs"
  value = {
    for repo in aws_ecr_repository.this : repo.name => repo.repository_url
  }
}

output "ecr_repository_arns" {
  description = "Map of ECR repository names to their ARNs"
  value = {
    for repo in aws_ecr_repository.this : repo.name => repo.arn
  }
}

output "lifecycle_policies" {
  description = "Map of repositories with lifecycle policies"
  value = {
    for repo in aws_ecr_lifecycle_policy.this : repo.repository => repo.policy
  }
}