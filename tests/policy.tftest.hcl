mock_provider "aws" {}

variables {
  target_ids = ["ou-abcd-11111111", "123456789012"]
}

run "default_policy" {
  command = plan

  assert {
    condition     = jsondecode(output.policy_json).Statement[0].Condition.StringNotEquals["aws:RequestedRegion"] == ["eu-west-2"]
    error_message = "Default allowed Region must be eu-west-2 only"
  }
  assert {
    condition     = contains(jsondecode(output.policy_json).Statement[0].NotAction, "iam:*") && contains(jsondecode(output.policy_json).Statement[0].NotAction, "cloudfront:*")
    error_message = "Global services must stay exempt"
  }
  assert {
    condition     = length(jsondecode(output.policy_json).Statement) == 2 && jsondecode(output.policy_json).Statement[1].Sid == "DenyBedrockCrossRegionInference"
    error_message = "Bedrock cross-Region inference is denied by default"
  }
  assert {
    condition     = output.policy_size < 5120
    error_message = "SCP is over the 5,120-character limit"
  }
  assert {
    condition     = length(aws_organizations_policy_attachment.this) == 2
    error_message = "One attachment per target"
  }
}

run "exemptions_and_no_bedrock_rule" {
  command = plan
  variables {
    exempt_principal_arns               = ["arn:aws:iam::*:role/BreakGlass"]
    deny_bedrock_cross_region_inference = false
  }
  assert {
    condition     = jsondecode(output.policy_json).Statement[0].Condition.ArnNotLike["aws:PrincipalARN"] == ["arn:aws:iam::*:role/BreakGlass"]
    error_message = "Exempt principals must be in ArnNotLike"
  }
  assert {
    condition     = length(jsondecode(output.policy_json).Statement) == 1
    error_message = "No Bedrock statement when disabled"
  }
}
