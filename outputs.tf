output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.subnets.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.subnets.private_subnet_ids
}

output "igw_id" {
  value = module.igw.igw_id
}

output "nat_gateway_ids" {
  value = module.nat.nat_gateway_ids
}

output "nat_gateway_public_ips" {
  value = module.nat.nat_public_ips
}

output "public_route_table_id" {
  value = module.route_tables.public_route_table_id
}

output "private_route_table_ids" {
  value = module.route_tables.private_route_table_ids
}
