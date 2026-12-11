# Run with credentials for the organisation's management account (or a delegated policy administrator).
provider "aws" {
  region = "eu-west-2"
}

module "uk_data_residency" {
  source = "../.."

  target_ids            = ["ou-abcd-11111111"] # start with a test OU, then the workloads OU
  exempt_principal_arns = ["arn:aws:iam::*:role/BreakGlass"]
}

output "policy_json" {
  value = module.uk_data_residency.policy_json
}
