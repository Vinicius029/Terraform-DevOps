resource "aws_instance" "app_prod" {
  ami                    = "ami-0b6c6ebed2801a5cb"
  instance_type          = "t2.micro"
  subnet_id              = "subnet-001c5eab27eb303fd"
  key_name               = aws_key_pair.minha_chave.key_name
  vpc_security_group_ids = [aws_security_group.app_sg.id]
  iam_instance_profile   = "ECR-EC2-ROLE"

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Name        = "app-prod"
    Provisioned = "Terraform"
  }
}

resource "aws_key_pair" "minha_chave" {
  key_name   = "my-key-pair"
  public_key = file("~/.ssh/minha-chave-aws.pub")
}

resource "aws_security_group" "app_sg" {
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

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "app-prod"
    Provisioned = "Terraform"
  }
}

variable "meu_ip" {
  description = "Meu IP para acesso SSH"
  type        = string
}

output "ip_publico" {
  value = aws_instance.app_prod.public_ip
}