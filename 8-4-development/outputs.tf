output "account_id" {
  description = "The AWS account ID"
  value       = data.aws_caller_identity.current.account_id
  sensitive   = true
}

output "region_name" {
  description = "The current AWS region"
  value       = data.aws_region.current.region
}

output "available_azs" {
  description = "Availability zones in this region"
  value       = data.aws_availability_zones.available.names
}

output "vpc_id" {
  description = "ID of the development VPC"
  value       = aws_vpc.development.id
}

output "combined_info" {
  description = "Account and region together"
  value       = "${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}"
  sensitive   = true
}