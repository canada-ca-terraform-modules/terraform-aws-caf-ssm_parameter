output "object" {
  description = "Returns the full aws_ssm_parameter resource object"
  value       = aws_ssm_parameter.this
  sensitive   = true
}

output "id" {
  description = "Returns the ID of the parameter (its name)"
  value       = aws_ssm_parameter.this.id
}

output "arn" {
  description = "Returns the ARN of the parameter"
  value       = aws_ssm_parameter.this.arn
}

output "name" {
  description = "Returns the name of the parameter"
  value       = aws_ssm_parameter.this.name
}

# --- resource-specific outputs below this line ---

output "version" {
  description = "Returns the version of the parameter, increased by every change of its value"
  value       = aws_ssm_parameter.this.version
}
