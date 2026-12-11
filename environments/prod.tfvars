environment = "prod"
aws_region  = "ap-southeast-2"
vpc_cidr    = "10.20.0.0/16"
subnets = {
  public_a = {
    cidr_block        = "10.20.1.0/24"
    availability_zone = "ap-southeast-2a"
    map_public_ip     = true
    tier              = "public"
  }

  public_b = {
    cidr_block        = "10.20.2.0/24"
    availability_zone = "ap-southeast-2b"
    map_public_ip     = true
    tier              = "public"
  }

  app_a = {
    cidr_block        = "10.20.11.0/24"
    availability_zone = "ap-southeast-2a"
    map_public_ip     = false
    tier              = "app"
  }

  app_b = {
    cidr_block        = "10.20.12.0/24"
    availability_zone = "ap-southeast-2b"
    map_public_ip     = false
    tier              = "app"
  }

  db_a = {
    cidr_block        = "10.20.21.0/24"
    availability_zone = "ap-southeast-2a"
    map_public_ip     = false
    tier              = "db"
  }

  db_b = {
    cidr_block        = "10.20.22.0/24"
    availability_zone = "ap-southeast-2b"
    map_public_ip     = false
    tier              = "db"
  }
}
db_instance_class    = "db.t3.micro"
db_allocated_storage = 20
db_multi_az          = true

key_name      = "devops-key"
instance_type = "t3.micro"

s3_bucket_name = "demo-bucket-vk-18"
