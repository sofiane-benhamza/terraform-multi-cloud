

variable "existent_ssh_key_name" {}
variable "instance_size" {}
variable "server_name" {}
variable "vpc" {}
variable "subnet" {}
variable "security_group" {}
variable "auto_assign_public_ip" {}
variable "approve_connection" {}


data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical owner ID for Ubuntu AMIs
}

resource "aws_instance" "web-server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_size
  key_name                    = var.existent_ssh_key_name
  subnet_id                   = var.subnet
  security_groups             = [var.security_group]
  associate_public_ip_address = var.auto_assign_public_ip
  tags = {
    Name = var.server_name
  }
}






