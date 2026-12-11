# A service control policy that keeps an AWS organisation (or some of its OUs and accounts) in UK regions.
# Based on the AWS example "Deny access to AWS based on the requested AWS Region"
# (github.com/aws-samples/service-control-policy-examples, Region-controls), with eu-west-2 as the only Region.

locals {
  # Global services with a single endpoint (mostly us-east-1) or no Region, exempted as in the AWS example.
  # AWS warns the example "might not include all of the latest global AWS services": add yours in extra_global_actions.
  global_actions = distinct(concat([
    "a4b:*", "acm:*", "aws-marketplace-management:*", "aws-marketplace:*", "aws-portal:*", "budgets:*", "ce:*",
    "chime:*", "cloudfront:*", "config:*", "cur:*", "directconnect:*", "ec2:DescribeRegions",
    "ec2:DescribeTransitGateways", "ec2:DescribeVpnGateways", "fms:*", "globalaccelerator:*", "health:*", "iam:*",
    "importexport:*", "kms:*", "mobileanalytics:*", "networkmanager:*", "organizations:*", "pricing:*", "route53:*",
    "route53domains:*", "route53-recovery-cluster:*", "route53-recovery-control-config:*",
    "route53-recovery-readiness:*", "s3:GetAccountPublic*", "s3:ListAllMyBuckets", "s3:ListMultiRegionAccessPoints",
    "s3:PutAccountPublic*", "shield:*", "sts:*", "support:*", "trustedadvisor:*", "waf-regional:*", "waf:*",
    "wafv2:*", "wellarchitected:*",
  ], var.extra_global_actions))

  exempt = length(var.exempt_principal_arns) == 0 ? {} : {
    ArnNotLike = { "aws:PrincipalARN" = var.exempt_principal_arns }
  }

  region_statement = {
    Sid       = "DenyOutsideAllowedRegions"
    Effect    = "Deny"
    NotAction = local.global_actions
    Resource  = "*"
    Condition = merge({ StringNotEquals = { "aws:RequestedRegion" = var.allowed_regions } }, local.exempt)
  }

  # Bedrock cross-Region inference profiles (eu., global., us. and others) can process prompts outside the
  # calling Region, including Regions not enabled in the account. There is no UK-only profile; in eu-west-2 call
  # models In-Region by their model ID instead.
  bedrock_statement = {
    Sid       = "DenyBedrockCrossRegionInference"
    Effect    = "Deny"
    Action    = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream", "bedrock:CreateModelInvocationJob"]
    Resource  = ["arn:aws:bedrock:*:*:inference-profile/*"]
    Condition = length(var.exempt_principal_arns) == 0 ? null : local.exempt
  }

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [local.region_statement],
      var.deny_bedrock_cross_region_inference ? [{ for k, v in local.bedrock_statement : k => v if v != null }] : []
    )
  })
}

resource "aws_organizations_policy" "uk_regions" {
  name        = var.policy_name
  description = "Deny actions outside ${join(", ", var.allowed_regions)}, except global services${var.deny_bedrock_cross_region_inference ? "; deny Bedrock cross-Region inference" : ""}"
  type        = "SERVICE_CONTROL_POLICY"
  content     = local.policy
  tags        = var.tags
}

resource "aws_organizations_policy_attachment" "this" {
  for_each  = toset(var.target_ids)
  policy_id = aws_organizations_policy.uk_regions.id
  target_id = each.value
}
