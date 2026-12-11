variable "vpc_id" {
  type = string
}
variable "igw_name" {
  type = string
}
variable "common_tags" {
  type = map(string)
}
variable "subnet_id" {
  description = "Public subnet where NAT Gateway will be created"
  type        = string
}

variable "nat_gateway_name" {
  description = "Name of NAT Gateway"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}