resource "aws_db_subnet_group" "main" {
  name = "devops-project-db-subnet-group"

  subnet_ids = [
    aws_subnet.db_a.id,
    aws_subnet.db_b.id
  ]

  tags = {
    Name    = "devops-project-db-subnet-group"
    Project = "DevOps-Project-1"
  }
}

resource "aws_db_instance" "mysql" {
  identifier = "devops-project-db"

  engine         = "mysql"
  engine_version = "8.0"

  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  max_allocated_storage = 50
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = "devops_login"
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]

  publicly_accessible = false
  multi_az            = false
  skip_final_snapshot = true
  deletion_protection = false

  backup_retention_period = 1

  tags = {
    Name        = "devops-project-rds"
    Environment = "dev"
    Project     = "DevOps-Project-1"
  }
}
