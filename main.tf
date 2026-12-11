data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create VPC
module "vpc" {
  source      = "./modules/vpc"
  vpc_name    = local.name_prefix
  cidr_block  = var.vpc_cidr
  common_tags = local.common_tags
  environment = var.environment
}

# Create six subnets using for_each
module "subnets" {
  source            = "./modules/subnet"
  for_each          = var.subnets
  vpc_id            = module.vpc.vpc_id
  subnet_name       = "${local.name_prefix}-${each.key}"
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
  map_public_ip     = each.value.map_public_ip
  common_tags       = local.common_tags
  environment       = var.environment
}

# Create Internet Gateway and NAT Gateway
module "network" {
  source           = "./modules/network"
  igw_name         = local.name_prefix
  nat_gateway_name = local.name_prefix
  vpc_id           = module.vpc.vpc_id
  subnet_id        = module.subnets["public_a"].subnet_id
  common_tags      = local.common_tags
  environment      = var.environment
}

# Create three route tables
resource "aws_route_table" "this" {
  for_each = local.route_tables

  vpc_id = module.vpc.vpc_id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-${each.value.name}-rt"
  })
}

# Create routes
resource "aws_route" "this" {
  for_each = local.routes

  route_table_id         = aws_route_table.this[each.key].id
  destination_cidr_block = each.value.destination

  gateway_id = each.value.target_type == "gateway" ? module.network.internet_gateway_id : null

  nat_gateway_id = each.value.target_type == "nat" ? module.network.nat_gateway_id : null
}

# Associate subnets with route tables
resource "aws_route_table_association" "this" {
  for_each = local.route_table_associations

  subnet_id      = module.subnets[each.key].subnet_id
  route_table_id = aws_route_table.this[each.value].id
}

# Create security groups
module "security" {
  source                     = "./modules/security-group"
  ssh_source_cidr            = var.vpc_cidr
  security_group_name        = local.name_prefix
  vpc_id                     = module.vpc.vpc_id
  security_group_description = var.security_group.security_group_description
  common_tags                = local.common_tags
  environment                = var.environment
}

# Create IAM role for EC2
resource "aws_iam_role" "app" {
  name = "${local.name_prefix}-app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

# Attach SSM policy to EC2 role
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Create instance profile
resource "aws_iam_instance_profile" "app" {
  name = "${local.name_prefix}-app-profile"
  role = aws_iam_role.app.name
}

# Create Application Load Balancer
module "alb" {
  source = "./modules/alb"

  name   = local.name_prefix
  vpc_id = module.vpc.vpc_id

  public_subnet_ids = [
    module.subnets["public_a"].subnet_id,
    module.subnets["public_b"].subnet_id
  ]

  alb_security_group_id = module.security.alb_security_group_id
  common_tags           = local.common_tags
}

# Create Java application EC2 instances
module "app" {
  source = "./modules/app"

  for_each = {
    app_a = module.subnets["app_a"].subnet_id
    app_b = module.subnets["app_b"].subnet_id
  }

  name              = "${local.name_prefix}-${each.key}"
  subnet_id         = each.value
  ami_id            = data.aws_ami.ubuntu.id
  instance_type     = var.instance_type
  security_group_id = module.security.app_security_group_id
  instance_profile  = aws_iam_instance_profile.app.name
  app_port          = 8080
  common_tags       = local.common_tags
}

# Register application EC2 instances with ALB
resource "aws_lb_target_group_attachment" "app" {
  for_each = module.app

  target_group_arn = module.alb.target_group_arn
  target_id        = each.value.instance_id
  port             = 8080
}

# Create RDS database
module "database" {
  source = "./modules/db"

  name = local.name_prefix

  vpc_id = module.vpc.vpc_id

  subnet_ids = [
    module.subnets["db_a"].subnet_id,
    module.subnets["db_b"].subnet_id
  ]

  security_group_id   = module.security.db_security_group_id
  db_name             = var.db_name
  db_username         = var.db_username
  instance_class      = var.db_instance_class
  allocated_storage   = var.db_allocated_storage
  multi_az            = var.db_multi_az
  deletion_protection = var.db_deletion_protection
  skip_final_snapshot = var.db_skip_final_snapshot

  final_snapshot_identifier = var.db_skip_final_snapshot ? null : var.db_final_snapshot_identifier

  common_tags = local.common_tags
}
