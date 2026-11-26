## One parameter per module instance. Exactly one of insecure_value (a value that is not secret, shown in plans,
## the usual choice for String and StringList), value (sensitive) or value_wo (write-only, never stored in state)
## carries the value.
locals {
  parameter-type = try(var.ssm_parameter.type, "String")
  value-keys     = [for k in ["insecure_value", "value", "value_wo"] : k if try(var.ssm_parameter[k], null) != null]
}

resource "aws_ssm_parameter" "this" {
  name             = local.parameter-name
  type             = local.parameter-type
  insecure_value   = try(var.ssm_parameter.insecure_value, null)
  value            = try(var.ssm_parameter.value, null)
  value_wo         = try(var.ssm_parameter.value_wo, null)
  value_wo_version = try(var.ssm_parameter.value_wo_version, null)
  description      = try(var.ssm_parameter.description, null)
  tier             = try(var.ssm_parameter.tier, null)
  data_type        = try(var.ssm_parameter.data_type, null)
  allowed_pattern  = try(var.ssm_parameter.allowed_pattern, null)
  key_id           = try(var.ssm_parameter.key_id, null)
  overwrite        = try(var.ssm_parameter.overwrite, null)
  region           = try(var.ssm_parameter.region, null)

  # Tags - Merging tags provided by ESLZ with tags provided by the user.
  tags = merge(var.tags, try(var.ssm_parameter.tags, {}), local.module_tag)

  lifecycle {
    precondition {
      condition     = length(local.value-keys) == 1
      error_message = "Set exactly one of ssm_parameter.insecure_value, ssm_parameter.value or ssm_parameter.value_wo (set: ${length(local.value-keys) == 0 ? "none" : join(", ", local.value-keys)})."
    }
    precondition {
      condition     = local.parameter-name != ""
      error_message = "The parameter name is empty: env and userDefinedString (or ssm_parameter.name) hold no character a parameter name allows (letters, digits, _ . - /)."
    }
    precondition {
      condition     = !startswith(local.name-first-level, "aws") && !startswith(local.name-first-level, "ssm")
      error_message = "Parameter ${local.parameter-name}: the first level of a name must not start with \"aws\" or \"ssm\" (any case); AWS reserves them."
    }
    precondition {
      condition     = length(local.name-levels) <= 15
      error_message = "Parameter ${local.parameter-name} has ${length(local.name-levels)} levels; a parameter hierarchy has at most 15."
    }
    precondition {
      condition     = try(var.ssm_parameter.value_wo, null) == null || try(var.ssm_parameter.value_wo_version, null) != null
      error_message = "ssm_parameter.value_wo needs ssm_parameter.value_wo_version: increase it to write a new value."
    }
  }
}
