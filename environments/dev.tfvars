environment = "dev"
aws_region  = "ap-southeast-2"

vpc_cidr = "10.0.0.0/16"

subnets = {
   public_a = {
    cidr_block        = "10.0.1.0/24"
    availability_zone = "ap-southeast-2a"
    map_public_ip     = true
    tier              = "public"
  }

  public_b = {
    cidr_block        = "10.0.2.0/24"
    availability_zone = "ap-southeast-2b"
    map_public_ip     = true
    tier              = "public"
  }

  app_a = {
    cidr_block        = "10.0.11.0/24"
    availability_zone = "ap-southeast-2a"
    map_public_ip     = false
    tier              = "app"
  }

  app_b = {
    cidr_block        = "10.0.12.0/24"
    availability_zone = "ap-southeast-2b"
     map_public_ip     = false
    tier              = "app"
  }

  db_a = {
    cidr_block        = "10.0.21.0/24"
    availability_zone = "ap-southeast-2a"
     map_public_ip     = false
    tier              = "db"
  }

  db_b = {
    cidr_block        = "10.0.22.0/24"
    availability_zone = "ap-southeast-2b"
     map_public_ip     = false
    tier              = "db"
  }
}
security_group = {
  security_group_description = "Security group for three-tier architecture"
}

instance_type = "t3.micro"

db_instance_class    = "db.t3.micro"
db_allocated_storage = 20
db_multi_az          = false
key_name             = "devops-key"

s3_bucket_name = "demo-bucket-vk-18"
