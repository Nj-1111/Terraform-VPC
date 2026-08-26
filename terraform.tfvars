region = "ap-south-1" # CHANGE: your AWS region

vpc_cidr = "10.0.0.0/26" # CHANGE: your VPC CIDR block

# <-- CHANGE: pick 2 AZs in the region above (must match the region!)
availability_zones = ["ap-south-1a", "ap-south-1b"]

# <-- CHANGE: subnet CIDR ranges. Must fall INSIDE vpc_cidr above.
# index 0 pairs with availability_zones[0], index 1 pairs with availability_zones[1]
public_subnet_cidrs  = ["10.0.0.0/28", "10.0.0.32/28"]
private_subnet_cidrs = ["10.0.0.16/28", "10.0.0.48/28"]


nat_gateway_count = 1 #CHANGE:1= single shared NAT (cheaper),2 = one NAT per AZ (HA, costs 2x)

project_name = "VPC-A" # <-- CHANGE: used as a prefix on every resource name
environment  = "dev"   # <-- CHANGE: dev / staging / prod / etc.

enable_dns_support   = true # rarely needs changing
enable_dns_hostnames = true # rarely needs changing

tags = {
  Owner = "platform-team" # <-- CHANGE: optional extra tags
}

