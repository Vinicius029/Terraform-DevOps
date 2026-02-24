terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
    region = "us-east-1"
}

resource "aws_instance" "LinuxServerTerraform" {
    ami = "ami-0b6c6ebed2801a5cb"
    instance_type = "t2.micro"
    subnet_id = "subnet-001c5eab27eb303fd"
    key_name = aws_key_pair.minha_chave.key_name
    vpc_security_group_ids = [aws_security_group.meu_sg.id]

    root_block_device {
        volume_size = 10    # tamanho em GB
        volume_type = "gp3" # tipo do disco (gp3 é o mais moderno e barato)
    }

    tags = {
        Name = "ec2-terraform"
    }
}

resource "aws_key_pair" "minha_chave" {
    key_name  = "my-key-pair"
    public_key = file("~/.ssh/minha-chave-aws.pub")
}

resource "aws_security_group" "meu_sg" {
  name        = "meu-security-group"
  description = "Permite SSH, HTTP e HTTPS"
  vpc_id      = "vpc-04295c0536f931677"  

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.meu_ip}/32"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

variable "meu_ip" {
  description = "Meu IP para acesso SSH"
  type        = string
}

output "ip_publico" {
  value = aws_instance.minha_ec2.public_ip
}