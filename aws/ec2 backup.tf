

variable "new_ssh_key_name" {}
variable "existent_ssh_key_name" {}
variable "instance_size" {}
variable "server_name" {}
variable "vpc" {}
variable "subnet" {}
variable "security_group" {}
variable "auto_assign_public_ip" {}

# i will provude just one the variable,  either new_ssh_key_name or existent_ssh_key_name, make terraform works 




resource "tls_private_key" "rsa-4096-certificate" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "deployer" {
  key_name   = var.new_ssh_key_name
  public_key = tls_private_key.rsa-4096-certificate.public_key_openssh
}

# data "aws_key_pair" "existing" {
#   key_name = var.existent_ssh_key_name
# }

resource "local_file" "private_key" {
  content  = tls_private_key.rsa-4096-certificate.private_key_pem
  filename = var.new_ssh_key_name
}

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
  key_name      = var.new_ssh_key_name != "nokey" ? aws_key_pair.deployer.key_name : var.existent_ssh_key_name
  subnet_id                   = var.subnet
  security_groups             = [var.security_group]
  associate_public_ip_address = var.auto_assign_public_ip
  tags = {
    Name = var.server_name
  }
}

# Conditional blocks for connection, file, and remote-exec
resource "null_resource" "execute" {
  count = var.auto_assign_public_ip ? 1 : 0

  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = tls_private_key.rsa-4096-certificate.private_key_pem
    host        = aws_instance.web-server.public_ip
  }

  provisioner "file" {
    source      = "script.sh"
    destination = "/tmp/script.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/script.sh",
      "sudo /tmp/script.sh",
    ]
  }
}






