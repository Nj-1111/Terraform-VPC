# Terraform VPC Stack

Provisions a VPC with 2 public + 2 private subnets, an Internet Gateway,
1 or 2 NAT gateways, and route tables connecting everything — fully
modularized, with remote state stored in S3.

## What gets created

| Resource | Count | Notes |
|---|---|---|
| VPC | 1 | |
| Subnets | 4 | 2 public, 2 private, one pair per AZ |
| Internet Gateway | 1 | attached to the VPC |
| NAT Gateway | 1 or 2 | controlled by `nat_gateway_count`. NAT #1 always sits in public subnet 1. NAT #2 is only created (in public subnet 2) if `nat_gateway_count = 2` |
| Elastic IP | 1 or 2 | one per NAT gateway, released automatically on `terraform destroy` |
| Route table (public) | 1 | shared by both public subnets → default route to IGW |
| Route table(s) (private) | 1 or 2 | if `nat_gateway_count = 1`: one shared table → the single NAT. If `= 2`: one table per AZ, each → the NAT in that AZ |

## Project layout

.
├── backend.tf # remote backend config (values left blank on purpose)
├── backend.hcl.example # template — copy to backend.hcl and fill in
├── providers.tf # AWS provider block
├── variables.tf # variable declarations (root)
├── main.tf # wires all modules together
├── outputs.tf # root-level outputs
├── terraform.tfvars # <-- YOUR values go here
└── modules/
├── vpc/ # the VPC itself
├── subnets/ # 2 public + 2 private subnets
├── igw/ # Internet Gateway
├── nat/ # NAT gateway(s) + Elastic IP(s)
└── route_tables/ # route tables + associations


## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- An AWS account with credentials configured locally (`aws configure`, or env vars, or an SSO profile)
- An S3 bucket already created in your target region, to hold Terraform state
  (Terraform will **not** create this bucket for you)

## Setup — first time only

### 1. Clone the repo
```bash
git clone https://github.com/Nj-1111/Terraform-VPC.git
cd Terraform-VPC
```

### 2. Create your backend config
This file holds your real S3 bucket name and is **not committed to git** (it's in `.gitignore`).

```bash
cp backend.hcl.example backend.hcl
```

Edit `backend.hcl`:
```hcl
bucket  = "your-actual-bucket-name"
key     = "vpc/terraform.tfstate"
region  = "ap-south-1"
encrypt = true
```

### 3. Set your hyperparameters
Edit `terraform.tfvars` — this is the only other file you normally touch:

```hcl
region = "ap-south-1"

vpc_cidr = "10.0.0.0/16"

availability_zones = ["ap-south-1a", "ap-south-1b"]

public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]

nat_gateway_count = 1   # 1 = single shared NAT | 2 = one NAT per AZ (HA, costs 2x)

project_name = "myproject"
environment  = "dev"
```

## Deploy

```bash
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

Type `yes` when prompted. Terraform will show you the VPC ID, subnet IDs,
NAT gateway ID(s), and public IP(s) as outputs once it finishes.

## Tear down

```bash
terraform destroy
```

This deletes everything in reverse order (route tables → NAT gateway →
Elastic IP release → subnets → IGW → VPC), so nothing is left running or
billing afterward.

> **Cost note:** NAT Gateways and their Elastic IPs are billed hourly even
> when idle. If this is a test/learning stack, destroy it when you're done.

## Going HA (2 NAT gateways)

Just change one line in `terraform.tfvars`:

```hcl
nat_gateway_count = 2
```

Then `terraform plan` / `terraform apply` again — Terraform will add the
second NAT gateway, EIP, and private route table without touching anything
else.

## Files you'll actually edit

| File | When |
|---|---|
| `terraform.tfvars` | Every time you want to change region, CIDRs, AZs, or NAT count |
| `backend.hcl` | Once, at initial setup (not committed to git) |

Everything else (`main.tf`, `variables.tf`, `outputs.tf`, and everything
under `modules/`) is logic/wiring and shouldn't normally need edits.
