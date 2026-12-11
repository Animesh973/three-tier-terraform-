output "security_group_id" {
  value = aws_security_group.alb.id
}
output "security_group_name" {
  description = "Name of the security group"
  value       = aws_security_group.alb.name
}
output "alb_security_group_id" {
  value = aws_security_group.alb.id
}

output "app_security_group_id" {
  value = aws_security_group.app.id
}

output "db_security_group_id" {
  value = aws_security_group.db.id
}