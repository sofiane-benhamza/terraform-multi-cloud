variable "db_allocated_storage" {}
variable "db_name" {}
variable "db_engine" {}
variable "db_engine_version" {}
variable "db_instance_class" {}
variable "db_username" {}
variable "db_password" {}
variable "skip_final_snapshot" {}
variable "db_instance_identifier" {}
variable "multi_az" {}
variable "storage_encrypted" {}
variable "db_port" {}




resource "aws_db_instance" "terraform" {
  identifier           = var.db_instance_identifier
  instance_class       = var.db_instance_class
  allocated_storage    = var.db_allocated_storage
  engine               = var.db_engine
  engine_version       = var.db_engine_version
  username             = var.db_username
  password             = var.db_password
  port                 = var.db_port
  multi_az = var.multi_az
  skip_final_snapshot   = var.skip_final_snapshot
  storage_encrypted = var.storage_encrypted

  tags = {
    Name = var.db_name
  }
}
