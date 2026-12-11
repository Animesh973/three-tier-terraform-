variable "vpc_name" {
  type = string
}

variable "cidr_block" {
  type = string
}

variable "environment" {
  type = string
}
variable "common_tags" {
  type = map(string)
}