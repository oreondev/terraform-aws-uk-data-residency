variable "target_ids" {
  description = "Organisation root, OU or account IDs to attach the policy to (r-xxxx, ou-xxxx-xxxxxxxx, 123456789012). Start with a test OU."
  type        = list(string)
}

variable "allowed_regions" {
  description = "Regions where regional services may be used. eu-west-2 (London) is the only AWS Region in the UK."
  type        = list(string)
  default     = ["eu-west-2"]
}

variable "exempt_principal_arns" {
  description = "IAM role ARN patterns the policy does not apply to, for example a break-glass role: arn:aws:iam::*:role/BreakGlass."
  type        = list(string)
  default     = []
}

variable "extra_global_actions" {
  description = "More global-service actions to exempt, for global services you use that are not in the AWS example list."
  type        = list(string)
  default     = []
}

variable "deny_bedrock_cross_region_inference" {
  description = "Deny Amazon Bedrock inference profiles (eu., global. and others), which can process prompts outside the UK."
  type        = bool
  default     = true
}

variable "policy_name" {
  description = "Name of the service control policy."
  type        = string
  default     = "uk-data-residency"
}

variable "tags" {
  description = "Tags for the policy."
  type        = map(string)
  default     = {}
}
