variable "identifier"      { type = string }
variable "engine"          { type = string default = "postgres" }
variable "engine_version"  { type = string default = "16.3" }
variable "instance_class"  { type = string default = "db.t4g.medium" }
variable "allocated_storage" { type = number default = 100 }
variable "subnet_ids"      { type = list(string) }
variable "vpc_security_group_ids" { type = list(string) }

resource "aws_db_subnet_group" "this" {
  name       = "${var.identifier}-subnets"
  subnet_ids = var.subnet_ids
}

resource "aws_db_instance" "this" {
  identifier              = var.identifier
  engine                  = var.engine
  engine_version          = var.engine_version
  instance_class          = var.instance_class
  allocated_storage       = var.allocated_storage
  storage_encrypted       = true
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = var.vpc_security_group_ids
  backup_retention_period = 14
  multi_az                = true
  deletion_protection     = true
  skip_final_snapshot     = false
  manage_master_user_password = true
}

output "endpoint" { value = aws_db_instance.this.endpoint }
output "id"       { value = aws_db_instance.this.id }
