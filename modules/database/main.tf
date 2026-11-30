# Mot de passe généré par Terraform : jamais écrit dans Git.
# Il est conservé uniquement dans le state, stocké chiffré dans le backend S3.
resource "random_password" "db" {
  length           = 20
  special          = true
  override_special = "!#%^*-_=+"
}

# Mot de passe stocké chiffré dans SSM Parameter Store : le backend le lit au démarrage,
# il n'apparaît ni dans Git ni dans le user_data des instances.
resource "aws_ssm_parameter" "db_password" {
  name        = "/${var.name_prefix}/db/password"
  description = "Mot de passe administrateur RDS"
  type        = "SecureString"
  value       = random_password.db.result

  tags = merge(var.tags, { Name = "${var.name_prefix}-db-password" })
}

# Groupe de sous-réseaux : la base est placée dans les sous-réseaux privés DB
resource "aws_db_subnet_group" "this" {
  name        = "${var.name_prefix}-db-subnets"
  description = "Sous-reseaux prives de la base"
  subnet_ids  = var.db_subnet_ids

  tags = merge(var.tags, { Name = "${var.name_prefix}-db-subnets" })
}

# Paramètres MySQL : connexions chiffrées (TLS) obligatoires
resource "aws_db_parameter_group" "this" {
  name        = "${var.name_prefix}-mysql8"
  family      = "mysql8.0"
  description = "Parametres MySQL du projet"

  parameter {
    name  = "require_secure_transport"
    value = "1"
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-mysql8" })
}

# Instance RDS MySQL privée et chiffrée
resource "aws_db_instance" "this" {
  identifier     = "${var.name_prefix}-db"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = var.db_instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.db_sg_id]
  parameter_group_name   = aws_db_parameter_group.this.name
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period = var.backup_retention_days
  skip_final_snapshot     = true
  deletion_protection     = false
  apply_immediately       = true

  tags = merge(var.tags, { Name = "${var.name_prefix}-db" })
}
