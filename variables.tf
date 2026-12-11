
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

variable "db_name" {
  description = "RDS database name."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "RDS master username."
  type        = string
  default     = "appadmin"
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GiB."
  type        = number
  default     = 20
}

variable "db_multi_az" {
  description = "Enable Multi-AZ for RDS."
  type        = bool
  default     = false
}

variable "db_deletion_protection" {
  description = "Enable RDS deletion protection."
  type        = bool
  default     = false
}

variable "db_skip_final_snapshot" {
  description = "Skip final snapshot when deleting RDS."
  type        = bool
  default     = true
}

variable "db_final_snapshot_identifier" {
  description = "Final snapshot identifier when deleting RDS."
  type        = string
  default     = "three-tier-final-snapshot"
}
variable "security_group" {
  type = object({
    security_group_description = string
  })
}