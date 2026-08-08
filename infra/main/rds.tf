# Empty instance this slice — no schema/migrations until Slice 1. Master
# password is RDS-managed (Secrets Manager), never touches Terraform state.
#
# Standard RDS Postgres, not Aurora Serverless v2: this AWS account is on a
# "free plan" that rejects standard Aurora cluster creation (requires AWS's
# newer --with-express-configuration path, which the Terraform provider
# doesn't support yet). db.t4g.micro + 20GB gp2 is Free Tier eligible and
# has no such restriction. Aurora Serverless v2 is deferred — see AGENTS.md.

resource "aws_db_subnet_group" "main" {
  name       = "autoquote-db"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "autoquote-db"
  }
}

resource "aws_db_instance" "main" {
  identifier     = "autoquote"
  engine         = "postgres"
  engine_version = "17.6"
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp2"
  storage_encrypted = true

  db_name  = "autoquote"
  username = "autoquote_admin"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  multi_az                = false
  publicly_accessible     = false
  backup_retention_period = 1
  apply_immediately       = true

  skip_final_snapshot = true # dev instance, torn down between sessions — no snapshot to manage
  deletion_protection = false

  tags = {
    Name = "autoquote-db"
  }
}
