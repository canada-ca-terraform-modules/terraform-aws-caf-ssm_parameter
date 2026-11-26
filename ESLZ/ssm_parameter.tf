terraform {
  required_version = ">= 1.9"
}

variable "ssm_parameters" {
  description = "SSM parameters to deploy, keyed by name"
  type        = any
  default     = {}
}

module "ssm_parameter" {
  source   = "github.com/canada-ca-terraform-modules/terraform-aws-caf-ssm_parameter.git?ref=v1.0.0"
  for_each = var.ssm_parameters

  userDefinedString = each.key
  env               = var.env
  ssm_parameter     = each.value
  tags              = var.tags
}
