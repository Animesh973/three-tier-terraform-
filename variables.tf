
variable "environment" {
  description = "Deployment environment: dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be dev or prod."
  }
}

variable "aws_region" {
  description = "AWS deployment region."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR range for the three-tier VPC."
  type        = string
}

variable "subnets" {
  description = "Public, application, and database subnets."

  type = map(object({
    cidr_block        = string
    availability_zone = string
    tier              = string
    map_public_ip     = bool
  }))
}

variable "instance_type" {
  description = "EC2 instance type for application servers."
  type        = string
  default     = "t3.micro"
}

variable "security_group" {
  type = object({
    security_group_description = string
  })
}
variable "runner_vpc_id" {
  description = "Existing VPC where the MySQL runner EC2 is deployed."
  type        = string
  default     = "vpc-098cf1933c17c6f66"
}

variable "runner_instance_id" {
  description = "Existing GitHub Actions runner EC2 instance ID."
  type        = string
  default     = "i-0bd02e59790a03e8b"
}

variable "runner_security_group_id" {
  description = "Security group attached to the MySQL runner EC2."
  type        = string
  default     = "sg-0510e7169426de6ce"
}
variable "runner_instance_name" {
  description = "Name tag of the existing GitHub Actions runner EC2."
  type        = string
    default     = null
}