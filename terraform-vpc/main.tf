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

# ── VPC ──────────────────────────────────────────────
resource "aws_vpc" "vpc-terraform" {
  cidr_block       = "10.0.0.0/16" 
  instance_tenancy = "default"

  tags = { Name = "vpc-terraform" }
}

# ── Subnet ───────────────────────────────────────────
resource "aws_subnet" "subnet-terraform" {
  vpc_id                  = aws_vpc.vpc-terraform.id
  cidr_block              = "10.0.5.0/24"
  map_public_ip_on_launch = true

  tags = { Name = "subnet-terraform" }
}

# ── Internet Gateway ──────────────────────────────────
resource "aws_internet_gateway" "gw-terraform" {
  vpc_id = aws_vpc.vpc-terraform.id 

  tags = { Name = "igw-terraform" }
}

# ── Route Table ───────────────────────────────────────
resource "aws_route_table" "rt-terraform-pub" {
  vpc_id = aws_vpc.vpc-terraform.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw-terraform.id
  }

  tags = { Name = "rt-terraform-pub" }
}

# ── Associação Route Table <-> Subnet ─────────────────
resource "aws_route_table_association" "rta-terraform" { 
  subnet_id      = aws_subnet.subnet-terraform.id
  route_table_id = aws_route_table.rt-terraform-pub.id
}

# ── Security Group ────────────────────────────────────
resource "aws_security_group" "meu_sg" {
  name        = "meu-security-group"
  description = "Permite SSH e HTTP"
  vpc_id      = aws_vpc.vpc-terraform.id 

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

# ── Key Pair ──────────────────────────────────────────
resource "aws_key_pair" "minha_chave" {
  key_name   = "my-key-pair"
  public_key = file("~/.ssh/minha-chave-aws.pub")
}

# ── EC2 ───────────────────────────────────────────────
resource "aws_instance" "LinuxServerTerraform" {
  ami                    = "ami-0b6c6ebed2801a5cb"
   instance_type          = "t2.micro"
  subnet_id              = aws_subnet.subnet-terraform.id 
  key_name               = aws_key_pair.minha_chave.key_name
  vpc_security_group_ids = [aws_security_group.meu_sg.id]

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = { Name = "ec2-terraform" }
}

# ── Variável ──────────────────────────────────────────
variable "meu_ip" {
  description = "Meu IP para acesso SSH"
  type        = string
}

# ── Output ────────────────────────────────────────────
output "ip_publico" {
  value = aws_instance.LinuxServerTerraform.public_ip 
}