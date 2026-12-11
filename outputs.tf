output "policy_id" {
  description = "ID of the service control policy."
  value       = aws_organizations_policy.uk_regions.id
}

output "policy_json" {
  description = "The policy document, for review before attaching. SCPs are limited to 5,120 characters."
  value       = local.policy
}

output "policy_size" {
  description = "Characters in the policy document (limit 5,120)."
  value       = length(local.policy)
}
