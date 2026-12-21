# terraform-aws-uk-data-residency

Keep an AWS organisation, or chosen OUs and accounts, in the UK: a service control policy that denies regional AWS services outside London (eu-west-2), keeps the global services working, and stops Amazon Bedrock cross-Region inference sending prompts to other countries.

UK customers, public bodies and regulated buyers increasingly ask where their data is processed. "We only use London" is easy to say and hard to prove when any developer can start a database in Frankfurt or call a model through an `eu.` inference profile. An SCP makes it a rule the account cannot break.

## What the policy does

1. **Denies every action outside `allowed_regions`**, using the condition key `aws:RequestedRegion`. The exempt global services (IAM, CloudFront, Route 53, Organizations, STS, Support, billing, WAF and others) are the list from AWS's own example policy, because their endpoints live in us-east-1 or have no Region.
2. **Denies Bedrock inference profiles.** Cross-Region inference profiles (`eu.`, `global.`, `us.` and others) can process prompts in any Region of their group, including Regions you have not enabled; there is no UK-only profile. With this on, Bedrock in eu-west-2 is used In-Region, by model ID, for the models that support it there. Global profiles are also caught by rule 1, because their Region-agnostic check has no Region.
3. **Exempts** the role patterns in `exempt_principal_arns`, for a break-glass role.

## Registries

- Terraform Registry: [oreondev/uk-data-residency/aws](https://registry.terraform.io/modules/oreondev/uk-data-residency/aws)
- OpenTofu Registry: [oreondev/uk-data-residency/aws](https://search.opentofu.org/module/oreondev/uk-data-residency/aws)

## Usage

Run it with the organisation's management account (or a delegated policy administrator):

```hcl
module "uk_data_residency" {
  source  = "oreondev/uk-data-residency/aws"
  version = "~> 0.1"

  target_ids            = ["ou-abcd-11111111"] # a test OU first, then your workloads OU
  exempt_principal_arns = ["arn:aws:iam::*:role/BreakGlass"]
}
```

Roll-out: attach to a test OU, run your normal deploys and a day of work, look for `AccessDenied ... explicit deny in a service control policy` in CloudTrail, add any global service you need to `extra_global_actions`, then attach to the real OUs. `policy_json` shows the document before anything is attached.

## Limits, so you can describe it accurately

- **SCPs do not apply to the management account** or to service-linked roles. Keep workloads out of the management account.
- **Existing resources are not moved.** The policy stops new activity outside the UK; find what already exists elsewhere (AWS Resource Explorer, or the Billing console by Region).
- **Global services stay global.** CloudFront caches at edge locations worldwide; IAM, Route 53 and Organizations data is global. If that matters, you need a contract-level answer, not a policy.
- **AWS warns its list may not include the newest global services.** If one you use is blocked, add it to `extra_global_actions`.
- **Control Tower** has a built-in Region deny control (landing zone setting, or `CT.MULTISERVICE.PV.1` per OU). Use it if you run Control Tower; this module is for organisations that do not, or that want the Bedrock rule and the exemption list in code.

A policy is evidence of a technical control, not a legal opinion on UK GDPR. Your records of processing and contracts still say where personal data goes.

## Tests

`terraform test` runs offline with a mocked provider: the Region condition, the global exemptions, the Bedrock statement, exemptions, the 5,120-character SCP limit.

## Related

- [terraform-google-uk-data-residency](https://github.com/oreondev/terraform-google-uk-data-residency): the same for Google Cloud.
- [London cloud region price index](https://www.oreonit.com/london-cloud-region-price-index-aws-azure-google-cloud/): what staying in London costs compared with other Regions.
- Built by [Oreon IT](https://www.oreonit.com), a DevOps consultancy in London. If you would like the organisation set up or reviewed, see our [AWS landing zone and Control Tower setup](https://www.oreonit.com/landing-zone-and-control-tower-setup-for-aws/).

## Licence

MIT. See [LICENSE](LICENSE).
