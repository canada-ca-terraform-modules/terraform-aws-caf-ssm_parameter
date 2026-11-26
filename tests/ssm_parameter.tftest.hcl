# One run per feature, proving both presence (when configured) and absence (when not), plus the naming edge cases
# found by brute force (the empty name; the cut at 1011 characters landing on a slash).

mock_provider "aws" {}

variables {
  env               = "Dev"
  userDefinedString = "app"
  tags              = { environment = "test" }
  ssm_parameter = {
    insecure_value = "tgw-0123456789abcdef0"
  }
}

# ---------------------------------------------------------------------------
# value and type
# ---------------------------------------------------------------------------
run "default_is_a_string_with_a_visible_value" {
  command = plan

  assert {
    condition     = aws_ssm_parameter.this.type == "String" && aws_ssm_parameter.this.insecure_value == "tgw-0123456789abcdef0"
    error_message = "type must default to String and insecure_value must be passed through"
  }
  assert {
    # tier and data_type are computed, so the mock fills them in; description and allowed_pattern are not.
    condition     = aws_ssm_parameter.this.description == null && aws_ssm_parameter.this.allowed_pattern == null
    error_message = "description and allowed_pattern must stay unset unless configured"
  }
  assert {
    condition     = aws_ssm_parameter.this.tags["environment"] == "test" && aws_ssm_parameter.this.tags["module"] == "terraform-aws-caf-ssm_parameter"
    error_message = "ESLZ tags and the module tag must be applied"
  }
}

run "a_secure_string_takes_a_sensitive_value_and_a_key" {
  command = plan

  variables {
    ssm_parameter = {
      type   = "SecureString"
      value  = "s3cr3t"
      key_id = "alias/app"
    }
  }

  assert {
    condition     = aws_ssm_parameter.this.type == "SecureString" && aws_ssm_parameter.this.key_id == "alias/app"
    error_message = "type and key_id must be passed through"
  }
  assert {
    condition     = nonsensitive(aws_ssm_parameter.this.value) == "s3cr3t"
    error_message = "value must be passed through"
  }
}

run "a_write_only_value_needs_a_version" {
  command = plan

  variables {
    ssm_parameter = {
      type             = "SecureString"
      value_wo         = "s3cr3t"
      value_wo_version = 2
    }
  }

  assert {
    condition     = aws_ssm_parameter.this.value_wo_version == 2
    error_message = "value_wo_version must be passed through"
  }
}

run "a_write_only_value_without_a_version_fails" {
  command = plan

  variables {
    ssm_parameter = {
      type     = "SecureString"
      value_wo = "s3cr3t"
    }
  }

  expect_failures = [aws_ssm_parameter.this]
}

run "no_value_fails" {
  command = plan

  variables {
    ssm_parameter = {}
  }

  expect_failures = [aws_ssm_parameter.this]
}

run "two_values_fail" {
  command = plan

  variables {
    ssm_parameter = {
      insecure_value = "a"
      value          = "b"
    }
  }

  expect_failures = [aws_ssm_parameter.this]
}

run "optional_arguments_are_passed_through" {
  command = plan

  variables {
    ssm_parameter = {
      type            = "StringList"
      insecure_value  = "rslvr-rr-1,rslvr-rr-2"
      description     = "Resolver rules of the profile"
      tier            = "Advanced"
      data_type       = "text"
      allowed_pattern = "^rslvr-rr-.*"
      overwrite       = true
      region          = "ca-central-1"
      tags            = { owner = "network" }
    }
  }

  assert {
    condition     = aws_ssm_parameter.this.type == "StringList" && aws_ssm_parameter.this.description == "Resolver rules of the profile" && aws_ssm_parameter.this.tier == "Advanced"
    error_message = "type, description and tier must be passed through"
  }
  assert {
    condition     = aws_ssm_parameter.this.data_type == "text" && aws_ssm_parameter.this.allowed_pattern == "^rslvr-rr-.*" && aws_ssm_parameter.this.overwrite == true && aws_ssm_parameter.this.region == "ca-central-1"
    error_message = "data_type, allowed_pattern, overwrite and region must be passed through"
  }
  assert {
    condition     = aws_ssm_parameter.this.tags["owner"] == "network" && aws_ssm_parameter.this.tags["environment"] == "test"
    error_message = "ssm_parameter.tags must be merged with the ESLZ tags"
  }
}

# ---------------------------------------------------------------------------
# naming
# ---------------------------------------------------------------------------
run "naming_auto_derived_path_keeps_case" {
  command = plan

  variables {
    env               = "ScDc"
    userDefinedString = "App-Config"
  }

  assert {
    condition     = aws_ssm_parameter.this.name == "/ScDc/App-Config"
    error_message = "The auto-derived name must be /<env>/<userDefinedString>, case kept"
  }
}

run "naming_custom_name_override" {
  command = plan

  variables {
    ssm_parameter = {
      name           = " /lz//ScDc-gcco/net/v1/tgw/P3NonProd/id! "
      insecure_value = "tgw-0123456789abcdef0"
    }
  }

  assert {
    condition     = aws_ssm_parameter.this.name == "/lz/ScDc-gcco/net/v1/tgw/P3NonProd/id"
    error_message = "ssm_parameter.name must override the derived name, with disallowed characters removed and repeated slashes collapsed"
  }
}

run "naming_truncation_never_ends_in_a_slash" {
  command = plan

  variables {
    # "/Dev/" plus 1005 characters puts the slash at position 1011, the last one kept by the cut.
    userDefinedString = "${join("", [for i in range(201) : "aaaaa"])}/bbbb"
  }

  assert {
    condition     = length(aws_ssm_parameter.this.name) == 1010 && !endswith(aws_ssm_parameter.this.name, "/")
    error_message = "A name cut at 1011 characters must not end in a slash"
  }
}

run "naming_maximum_length" {
  command = plan

  variables {
    userDefinedString = join("", [for i in range(110) : "aaaaaaaaaa"])
  }

  assert {
    condition     = length(aws_ssm_parameter.this.name) == 1011
    error_message = "A name must be cut to 1011 characters"
  }
}

run "naming_empty_name_fails" {
  command = plan

  variables {
    env               = "!!"
    userDefinedString = "///"
  }

  expect_failures = [aws_ssm_parameter.this]
}

run "naming_reserved_prefix_fails" {
  command = plan

  variables {
    ssm_parameter = {
      name           = "/AWS-config/x"
      insecure_value = "a"
    }
  }

  expect_failures = [aws_ssm_parameter.this]
}

run "naming_more_than_15_levels_fails" {
  command = plan

  variables {
    userDefinedString = "a/b/c/d/e/f/g/h/i/j/k/l/m/n/o"
  }

  expect_failures = [aws_ssm_parameter.this]
}
