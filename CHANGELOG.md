# Changelog

All notable changes to this module are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This file must be updated as part of every change to this module.

## [Unreleased]

### Changed

- The `name` example of `ESLZ/ssm_parameter.tfvars` is a generic path: a landing zone's contract paths are spelled in one place
  (the contract modules of the repository), not in examples.

## [1.0.0]

### Added

- Initial release: one `aws_ssm_parameter` per module instance, declared with a single `ssm_parameter = each.value`.
- The value is exactly one of `insecure_value` (not secret, shown in plans), `value` (sensitive) or `value_wo`
  (write-only, with `value_wo_version`); preconditions enforce it.
- Name `/<env>/<userDefinedString>`, case kept, overridable with a full path in `name`; sanitized to the allowed
  characters, repeated slashes collapsed, cut at 1011 characters without a trailing slash; preconditions reject an
  empty name, more than 15 levels and a first level starting with `aws` or `ssm`.
- Outputs `id`, `arn`, `name`, `version` and `object`.
