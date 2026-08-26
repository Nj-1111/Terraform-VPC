# Public: one shared route table for both public subnets -> IGW
resource "aws_route_table" "public" {
  vpc_id = var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = var.igw_id
  }

  tags = merge(var.tags, { Name = "${var.name}-public-rt" })
}

resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_ids)
  subnet_id      = var.public_subnet_ids[count.index]
  route_table_id = aws_route_table.public.id
}

# Private: table count and NAT target auto-adjust based on
# terraform.tfvars -> nat_gateway_count. No manual editing needed here.
resource "aws_route_table" "private" {
  count  = var.nat_gateway_count == 1 ? 1 : length(var.private_subnet_ids)
  vpc_id = var.vpc_id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = var.nat_gateway_ids[var.nat_gateway_count == 1 ? 0 : count.index]
  }

  tags = merge(var.tags, {
    Name = var.nat_gateway_count == 1 ? "${var.name}-private-rt" : "${var.name}-private-rt-${count.index + 1}"
  })
}

resource "aws_route_table_association" "private" {
  count          = length(var.private_subnet_ids)
  subnet_id      = var.private_subnet_ids[count.index]
  route_table_id = var.nat_gateway_count == 1 ? aws_route_table.private[0].id : aws_route_table.private[count.index].id
}