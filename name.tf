## aws_ssm_parameter `name`: letters, digits and _ . - plus / for the hierarchy, at most 1011 characters, at most
## 15 levels, and the first level must not start with "aws" or "ssm" (any case). Names are case-sensitive, so the
## case of env and userDefinedString is kept. A name ending in "/" is not valid, so the cut is trimmed.
## The auto-derived name is the path "/<env>/<userDefinedString>"; ssm_parameter.name overrides it with a full path
## (or a flat name), run through the same sanitization. A contract publisher always passes the exact path.
locals {
  name-regex = "/[^0-9A-Za-z_.\\-\\/]/"

  name-auto   = "/${replace(var.env, local.name-regex, "")}/${replace(var.userDefinedString, local.name-regex, "")}"
  name-custom = try(var.ssm_parameter.name, null)

  # Sanitize, collapse repeated slashes, truncate, then trim the trailing slash the cut can leave.
  name-sanitized = replace(replace(local.name-custom != null ? local.name-custom : local.name-auto, local.name-regex, ""), "/\\/+/", "/")
  parameter-name = trimsuffix(substr(local.name-sanitized, 0, 1011), "/")

  name-levels      = [for s in split("/", trimprefix(local.parameter-name, "/")) : s if s != ""]
  name-first-level = lower(try(local.name-levels[0], ""))
}
