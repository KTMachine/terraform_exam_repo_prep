# Create Subnets
resource "aws_subnet" "this" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = each.value.public

  tags = merge(local.common_tags, { Name = "${each.key}-subnet" })
}
moved {
  from = aws_subnet.public
  to   = aws_subnet.this["public"]
}

moved {
  from = aws_subnet.private
  to   = aws_subnet.this["private"]
}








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