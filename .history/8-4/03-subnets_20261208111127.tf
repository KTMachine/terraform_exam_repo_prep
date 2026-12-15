# Create Subnets









# resource "aws_subnet" "public" {
#   vpc_id                  = aws_vpc.main.id
#   cidr_block              = var.public_subnet_cidr
#   availability_zone       = var.availability_zone
#   map_public_ip_on_launch = true

#   tags = {
#     Name        = "public-subnet"
#     Environment = var.environment
#   }
# }

# resource "aws_subnet" "private" {
#   vpc_id            = aws_vpc.main.id
#   cidr_block        = var.private_subnet_cidr
#   availability_zone = var.availability_zone

#   tags = {
#     Name        = "private-subnet"
#     Environment = var.environment
#   }
# }