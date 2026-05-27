output "rds_cluster_id" {
  description = "RDS Cluster ID"
  value       = aws_rds_cluster.main.id
}

output "rds_cluster_arn" {
  description = "RDS Cluster ARN"
  value       = aws_rds_cluster.main.arn
}

output "rds_cluster_endpoint" {
  description = "RDS Cluster Writer Endpoint"
  value       = aws_rds_cluster.main.endpoint
}

output "rds_cluster_reader_endpoint" {
  description = "RDS Cluster Reader Endpoint"
  value       = aws_rds_cluster.main.reader_endpoint
}

output "rds_instance_id" {
  description = "RDS Instance ID"
  value       = aws_rds_cluster_instance.main.id
}

output "rds_instance_arn" {
  description = "RDS Instance ARN"
  value       = aws_rds_cluster_instance.main.arn
}

output "rds_master_username" {
  description = "Master username"
  value       = var.db_username
}

output "rds_master_password" {
  description = "Master password (auto-generated)"
  value       = random_password.db_password.result
  sensitive   = true
}

output "rds_database_name" {
  description = "Database name"
  value       = var.database_name
}

output "rds_database_port" {
  description = "Database port"
  value       = var.db_port
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "security_group_id" {
  description = "Security Group ID"
  value       = aws_security_group.rds.id
}

output "rds_summary" {
  description = "RDS Aurora Summary"
  value = {
    cluster_id          = aws_rds_cluster.main.id
    writer_endpoint     = aws_rds_cluster.main.endpoint
    reader_endpoint     = aws_rds_cluster.main.reader_endpoint
    database_name       = var.database_name
    username            = var.db_username
    port                = var.db_port
    instance_class      = var.instance_class
    instance_id         = aws_rds_cluster_instance.main.id
    backup_retention    = var.backup_retention_period
    encryption_enabled  = true
    region              = var.aws_region
  }
}

output "connection_string" {
  description = "MySQL connection string"
  value       = "mysql://${var.db_username}:PASSWORD@${aws_rds_cluster.main.endpoint}:${var.db_port}/${var.database_name}"
}