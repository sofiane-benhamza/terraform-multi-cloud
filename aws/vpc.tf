variable "cidr_block" {}
variable "name" {}
variable "tenancy" {}



resource "aws_vpc" "main" {
  cidr_block       = var.cidr_block
  instance_tenancy = var.tenancy

  tags = {
    Name = var.name
  }
}