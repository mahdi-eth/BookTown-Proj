terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 4.16" }
  }
}

provider "aws" { region = "us-east-1" }

resource "aws_security_group" "booktown_sg" {
  name = "booktown_sg_final"
  ingress { from_port = 80; to_port = 80; protocol = "tcp"; cidr_blocks = ["0.0.0.0/0"] }
  ingress { from_port = 22; to_port = 22; protocol = "tcp"; cidr_blocks = ["0.0.0.0/0"] }
  egress { from_port = 0; to_port = 0; protocol = "-1"; cidr_blocks = ["0.0.0.0/0"] }
}

resource "aws_key_pair" "deployer" {
  key_name = "booktown-key-final"
  public_key = var.public_key
}

resource "aws_instance" "app_server" {
  ami = "ami-053b0d53c279acc90" # Ubuntu 22.04
  instance_type = "t3.micro"
  key_name = aws_key_pair.deployer.key_name
  security_groups = [aws_security_group.booktown_sg.name]

  user_data = <<-EOF
              #!/bin/bash
              sudo apt update -y && sudo apt install docker.io -y
              sudo systemctl start docker && sudo usermod -aG docker ubuntu
              EOF
  tags = { Name = "BookTown-Server" }
}

output "instance_ip" { value = aws_instance.app_server.public_ip }
variable "public_key" { type = string }
