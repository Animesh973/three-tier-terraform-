locals {
  name_prefix = "${var.environment}-three-tier"

  common_tags = {
    Project     = "three-tier-architecture"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  route_tables = {
    public = {
      name = "public"
    }
    app = {
      name = "app-private"
    }
    db = {
      name = "db-private"
    }
  }

  route_table_associations = {
    public_a = "public"
    public_b = "public"
    app_a    = "app"
    app_b    = "app"
    db_a     = "db"
    db_b     = "db"
  }

  routes = {
    public = {
      destination = "0.0.0.0/0"
      target_type = "gateway"
    }
    app = {
      destination = "0.0.0.0/0"
      target_type = "nat"
    }
  }
}