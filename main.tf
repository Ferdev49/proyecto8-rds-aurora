# ===== RANDOM PASSWORD =====
resource "random_password" "db_password" {
  length  = 16
  special = true
}

# ===== VPC =====
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# ===== DB SUBNETS =====
resource "aws_subnet" "db_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.db_subnet_1_cidr
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "${var.project_name}-db-subnet-1"
  }
}

resource "aws_subnet" "db_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.db_subnet_2_cidr
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "${var.project_name}-db-subnet-2"
  }
}

# ===== DB SUBNET GROUP =====
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = [aws_subnet.db_1.id, aws_subnet.db_2.id]

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

# ===== SECURITY GROUP =====
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Security group for RDS Aurora"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = var.db_port
    to_port     = var.db_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

# ===== RDS AURORA CLUSTER =====
resource "aws_rds_cluster" "main" {
  cluster_identifier      = "${var.project_name}-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.11.2"
  database_name           = var.database_name
  master_username         = var.db_username
  master_password         = random_password.db_password.result
  port                    = var.db_port
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]

  preferred_backup_window      = "03:00-04:00"
  preferred_maintenance_window = "mon:04:00-mon:05:00"
  backup_retention_period      = var.backup_retention_period
  
  enabled_cloudwatch_logs_exports = ["error", "slowquery"]
  storage_encrypted               = true
  skip_final_snapshot             = var.skip_final_snapshot

  tags = {
    Name = "${var.project_name}-cluster"
  }

  depends_on = [aws_db_subnet_group.main]
}

# ===== SINGLE RDS CLUSTER INSTANCE =====
resource "aws_rds_cluster_instance" "main" {
  identifier         = "${var.project_name}-instance-1"
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = var.instance_class
  engine             = aws_rds_cluster.main.engine
  engine_version     = aws_rds_cluster.main.engine_version

  publicly_accessible = false

  tags = {
    Name = "${var.project_name}-instance-1"
  }
}

# ===== CLOUDWATCH LOG GROUPS =====
resource "aws_cloudwatch_log_group" "rds_error" {
  name              = "/aws/rds/cluster/${var.project_name}/error"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-error-logs"
  }
}

resource "aws_cloudwatch_log_group" "rds_slowquery" {
  name              = "/aws/rds/cluster/${var.project_name}/slowquery"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-slowquery-logs"
  }
}

# ===== DATA SOURCE =====
data "aws_availability_zones" "available" {
  state = "available"
}