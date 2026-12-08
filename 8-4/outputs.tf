output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.main.id
}

output "vpc_arn" {
  description = "ARN of the created VPC"
  value       = aws_vpc.main.arn
}

output "vpc_cidr" {
  description = "CIDR block of the created VPC"
  value       = aws_vpc.main.cidr_block
}

output "subnet_ids" {
  description = "Subnet IDs by name"
  value       = { for k, s in aws_subnet.this : k => s.id }
}

output "route_table_ids" {
  description = "Route table IDs"
  value = {
    public  = aws_route_table.public.id
    private = aws_route_table.private.id
  }
}

# output "public_subnet_id" {
#   description = "ID of the public subnet"
#   value       = aws_subnet.public.id
# }

# output "private_subnet_id" {
#   description = "ID of the private subnet"
#   value       = aws_subnet.private.id
# }

# output "route_table_id" {
#   description = "ID of the main route table"
#   value       = aws_route_table.main.id
# }

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.example.id
}

output "azs" {
  description = "Availability zones in this region"
  value       = data.aws_availability_zones.available.names
}