environment = "prod"
aws_region  = "ap-southeast-2"
vpc_cidr    = "10.20.0.0/16"
subnet_cidrs = {
  public_a = "10.20.1.0/24"
  public_b = "10.20.2.0/24"

  app_a = "10.20.11.0/24"
  app_b = "10.20.12.0/24"

  db_a = "10.20.21.0/24"
  db_b = "10.20.22.0/24"
}

db_instance_class    = "db.t3.micro"
db_allocated_storage = 20
db_multi_az          = true

key_name      = "devops-key"
instance_type = "t3.micro"

s3_bucket_name = "demo-bucket-vk-18"
