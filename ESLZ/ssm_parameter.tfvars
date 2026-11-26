ssm_parameters = {
  app-config = {                  # Key defines the userDefinedString; the name is "/<env>/app-config"
    insecure_value = "some-value" # A value that is not secret, shown in plans (set exactly one of insecure_value, value, value_wo)
    # type         = "String"      # Optional: String (default), StringList (comma-separated) or SecureString

    # --- Naming ---
    # name = "/platform/app-config/id" # Optional: full path (or flat name) overriding "/<env>/<key>";
    #                                  # letters, digits, _ . - /, at most 1011 characters and 15 levels,
    #                                  # the first level not starting with aws or ssm

    # --- Secret values (SecureString) ---
    # value            = "s3cr3t"  # Instead of insecure_value: a sensitive value, hidden in plans but kept in state
    # value_wo         = "s3cr3t"  # Instead of insecure_value: write-only, never kept in state; needs value_wo_version
    # value_wo_version = 1         # Required with value_wo: increase it to write a new value
    # key_id           = "alias/app" # Optional: KMS key of a SecureString (default: the AWS managed key)

    # --- The remaining aws_ssm_parameter arguments ---
    # description     = "What the value is for" # Optional
    # tier            = "Standard"  # Optional: Standard (default, 4 KB, free), Advanced (8 KB, policies, RAM sharing) or Intelligent-Tiering
    # data_type       = "text"      # Optional: text (default), aws:ec2:image or aws:ssm:integration
    # allowed_pattern = "^tgw-.*"   # Optional: regular expression the value must match
    # overwrite       = false       # Optional: overwrite a parameter that already exists outside this state
    # region          = "ca-central-1" # Optional: Default: the provider's region
    # tags = {                      # Optional: merged with ESLZ-level tags
    #   owner = "team-x"
    # }
  }
}
