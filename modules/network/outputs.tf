output "igw_id" {
  value = aws_internet_gateway.this.id
}

output "nat_gateway_id" {
  description = "ID of NAT Gateway"
  value       = aws_nat_gateway.this.id
}

output "nat_public_ip" {
  description = "Elastic IP of NAT Gateway"
  value       = aws_nat_gateway.this.public_ip
}
output "internet_gateway_id" {
  value = aws_internet_gateway.this.id
}