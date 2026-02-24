# Define o provider (AWS)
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

# Cria a instância EC2
resource "aws_instance" "minha_ec2" {
  ami           = "ami-0b6c6ebed2801a5cb"  
  instance_type = "t2.micro"               
  subnet_id     = "subnet-001c5eab27eb303fd"

  tags = {
    Name = "minha-ec2-terraform"
  }
}