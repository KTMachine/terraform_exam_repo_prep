output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "List, for the ALB"
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "Map of AZ => subnet ID, for the ASG"
  value       = { for az, s in aws_subnet.private : az => s.id }
}

output "first_private_subnet_id" {
  description = "For the EC2 Instance Connect Endpoint"
  value       = aws_subnet.private[local.azs[0]].id
}
