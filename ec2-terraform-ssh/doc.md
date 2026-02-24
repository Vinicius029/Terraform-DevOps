## Terrarform com aws_key_pair, aws_security_group, aws_instance e aws_ebs_volume

### Passo 1 — Gerar o par de chaves SSH
```bash
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/minha-chave-aws
```
 - `~/.ssh/minha-chave-aws` - Chave privado
 - `~/.ssh/minha-chave-aws.pub` - Chave pública

### Passo 2 — Criar o aws_key_pair no Terraform
```tf
    resource "aws_key_pair" "minha_chave" {
        key_name   = "minha-chave-aws"
        public_key = file("~/.ssh/minha-chave-aws.pub")
    }
```
- key_name — nome que vai aparecer no console da AWS
- public_key — lê o arquivo .pub que você gerou no passo 1
- file() — é uma função do Terraform que lê o conteúdo de um arquivo

### Passo 3 — Criar o aws_security_group
```tf
resource "aws_security_group" "meu_sg" {
  name        = "meu-security-group"
  description = "Permite SSH, HTTP e HTTPS"
  vpc_id      = "vpc-xxxxxxxx"  # ID da sua VPC

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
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
```
- ingress — regras de entrada (tráfego chegando na instância)
- egress — regras de saída (tráfego saindo da instância)
- cidr_blocks = ["${var.meu_ip}/32"] — permite acesso somente do meu IP
- protocol = "-1" no egress significa "todos os protocolos"
- vpc_id — você precisa informar em qual VPC o security group será criado

```bash
    # Descobrir a VPC na AWS
    aws ec2 describe-vpcs --query "Vpcs[*].{ID:VpcId}" --output table
```

### Passo 4 — Criar a aws_instance com tudo junto
```tf
    resource "aws_instance" "minha_ec2" {
        ami                    = "ami-0c02fb55956c7d316"
        instance_type          = "t2.micro"
        subnet_id              = "subnet-001c5eab27eb303fd"
        key_name               = aws_key_pair.minha_chave.key_name
        vpc_security_group_ids = [aws_security_group.meu_sg.id]

        root_block_device {
            volume_size = 10  
            volume_type = "gp3" 
        }

        tags = {
            Name = "minha-ec2-com-acesso"
        }
    }
```
- key_name = aws_key_pair.minha_chave.key_name — referencia o recurso de chave que criamos. Isso é uma referência entre recursos no Terraform
- vpc_security_group_ids — lista de security groups aplicados à instância, também referenciando o recurso criado acima
- root_block_device — configura o disco principal da instância

## Declarando uma variavel
```tf
    variable "meu_ip" {
        description = "Meu IP para acesso SSH"
        type        = string
    }
```
## Criando a instância
```bash
    terraform init

    terraform plan

    terraform apply -var="meu_ip=MEU_IP"

    terraform destroy
```

## Acessar via SSH
```bash
    ssh -i ~/.ssh/minha-chave-aws ubuntu@<IP_PUBLICO>
```