variable "tags" {
  description = "Tags applied to all resources (merged with ssm_parameter.tags)"
  type        = map(string)
  default     = {}
}

variable "env" {
  description = "(Required) env value used in name generation"
  type        = string
}

variable "userDefinedString" {
  description = "(Required) UserDefinedString part of the name of the parameter"
  type        = string
}

variable "ssm_parameter" {
  description = "(Required) Object describing the parameter and its value (see TFVars Parameters in the README). Optional `name` key overrides the auto-derived \"/<env>/<userDefinedString>\" path."
  type        = any
  default     = {}
}
