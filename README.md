# terraform-aws-caf-ssm_parameter

CAF-compliant Terraform module for creating one SSM Parameter Store parameter per module instance. Supports the `aws_ssm_parameter` resource of aws provider `~> 6.68` (tested against `6.68.0`).

## Usage

### ESLZ module block (`ESLZ/ssm_parameter.tf`)

```hcl
module "ssm_parameter" {
  source   = "github.com/canada-ca-terraform-modules/terraform-aws-caf-ssm_parameter.git?ref=v1.0.0"
  for_each = var.ssm_parameters

  userDefinedString = each.key
  env               = var.env
  ssm_parameter     = each.value
  tags              = var.tags
}
```

Config is always a map keyed by name, so one stack can carry any number of parameters. See [`ESLZ/ssm_parameter.tfvars`](ESLZ/ssm_parameter.tfvars) for the full set of `ssm_parameter` object parameters.

A stack that publishes values for other layers to read (a layer contract) passes each parameter's exact path in `name` and the value in `insecure_value`, so the path never depends on the auto-derived name and the plan shows every value that changes.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.68 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.70.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_ssm_parameter.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_env"></a> [env](#input\_env) | (Required) env value used in name generation | `string` | n/a | yes |
| <a name="input_ssm_parameter"></a> [ssm\_parameter](#input\_ssm\_parameter) | (Required) Object describing the parameter and its value (see TFVars Parameters in the README). Optional `name` key overrides the auto-derived "/<env>/<userDefinedString>" path. | `any` | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to all resources (merged with ssm\_parameter.tags) | `map(string)` | `{}` | no |
| <a name="input_userDefinedString"></a> [userDefinedString](#input\_userDefinedString) | (Required) UserDefinedString part of the name of the parameter | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | Returns the ARN of the parameter |
| <a name="output_id"></a> [id](#output\_id) | Returns the ID of the parameter (its name) |
| <a name="output_name"></a> [name](#output\_name) | Returns the name of the parameter |
| <a name="output_object"></a> [object](#output\_object) | Returns the full aws\_ssm\_parameter resource object |
| <a name="output_version"></a> [version](#output\_version) | Returns the version of the parameter, increased by every change of its value |
<!-- END_TF_DOCS -->

## TFVars Parameters

Every key of the `ssm_parameter` object. Set exactly one of `insecure_value`, `value` and `value_wo`.

| Parameter | Type | Default | Description |
| --------- | ---- | ------- | ----------- |
| `name` | string | `null` | Optional full path (or flat name) used as the whole name. When omitted, defaults to `"/<env>/<userDefinedString>"`. Either way the case is kept, characters other than letters, digits, `_ . - /` are removed, repeated slashes are collapsed and the name is cut to 1011 characters without a trailing slash. A name must not be empty, must have at most 15 levels, and its first level must not start with `aws` or `ssm`. |
| `type` | string | `String` | `String`, `StringList` (comma-separated) or `SecureString`. |
| `insecure_value` | string | `null` | A value that is not secret, shown in plans. The usual choice for `String` and `StringList`. |
| `value` | string | `null` | A sensitive value, hidden in plans but kept in state. |
| `value_wo` / `value_wo_version` | string / number | `null` | A write-only value, never kept in state. `value_wo_version` is required with it; increase it to write a new value. |
| `key_id` | string | AWS managed key | KMS key of a `SecureString`. |
| `description` | string | `null` | What the value is for. |
| `tier` | string | `Standard` | `Standard` (4 KB, free), `Advanced` (8 KB, parameter policies, RAM sharing) or `Intelligent-Tiering`. |
| `data_type` | string | `text` | `text`, `aws:ec2:image` or `aws:ssm:integration`. |
| `allowed_pattern` | string | `null` | Regular expression the value must match. |
| `overwrite` | bool | `null` | Overwrite a parameter that already exists outside this state. |
| `region` | string | provider region | Region of the parameter. |
| `tags` | map(string) | `{}` | Merged with ESLZ-level tags. |

## Scope

The module covers `aws_ssm_parameter`, the only resource with that prefix. `scripts/coverage_check.sh hashicorp/aws 6.68.0 aws_ssm_parameter .` reports full parity.

Reading parameters (`data "aws_ssm_parameter"`, `data "aws_ssm_parameters_by_path"`) is done by the consumer, not by this module. Sharing an `Advanced` parameter with another account through RAM is not part of this module (`aws_ram_*` has its own lifecycle).
