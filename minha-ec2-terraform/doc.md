# Terraform — Criando uma EC2 na AWS

Documentação de aprendizado sobre o uso do Terraform para provisionar uma instância EC2 na AWS.

---

## O que é Terraform?

Terraform é uma ferramenta de **Infrastructure as Code (IaC)** criada pela HashiCorp. Em vez de criar recursos clicando no console da AWS, você escreve arquivos de configuração `.tf` descrevendo a infraestrutura desejada, e o Terraform se encarrega de criar, atualizar ou destruir esses recursos.

**Vantagens:**
- Reprodutibilidade — qualquer pessoa pode recriar o mesmo ambiente
- Versionamento — o código pode ser salvo no Git
- Automação — elimina processos manuais no console

---

## Pré-requisitos

### 1. Instalar AWS CLI v2

```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
aws --version
```

> Se o `unzip` não estiver instalado: `sudo apt install unzip -y`

### 2. Configurar credenciais AWS

```bash
aws configure
```

Serão solicitadas 4 informações:

```
AWS Access Key ID:      sua_access_key
AWS Secret Access Key:  sua_secret_key
Default region name:    us-east-1
Default output format:  json
```

**Como obter as credenciais:**
1. No console AWS, clique no seu nome (canto superior direito)
2. Vá em **Security credentials**
3. Role até **Access keys** e clique em **Create access key**
4. Copie o `Access Key ID` e o `Secret Access Key` — o secret só aparece uma vez!

**Verificar se está funcionando:**

```bash
aws sts get-caller-identity
```

Se retornar seu `Account ID`, está tudo certo.

> ⚠️ **Boa prática:** Evite usar o usuário root. Crie um usuário IAM com permissão `AdministratorAccess` e use as credenciais dele.

### 3. Instalar Terraform

Baixe em: https://developer.hashicorp.com/terraform/install

```bash
terraform version
```

---

## Estrutura do projeto

```
minha-ec2-terraform/
└── main.tf
```

---

## O arquivo `main.tf`

```hcl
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

resource "aws_instance" "minha_ec2" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"
  subnet_id     = "subnet-001c5eab27eb303fd"

  tags = {
    Name = "minha-ec2-terraform"
  }
}
```

---

## Explicação detalhada de cada bloco

### Bloco `terraform {}`

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

Configura o próprio Terraform e declara quais **providers** (plugins) o projeto precisa.

| Campo | Descrição |
|---|---|
| `source` | De onde baixar o plugin (`hashicorp/aws` = registro oficial) |
| `version = "~> 5.0"` | Aceita versão 5.x mas não 6.0, evitando quebras por atualização |

> O `terraform init` lê esse bloco para saber o que baixar.

---

### Bloco `provider "aws" {}`

```hcl
provider "aws" {
  region = "us-east-1"
}
```

Configura **como** o Terraform se conecta à AWS.

| Campo | Descrição |
|---|---|
| `region` | Região onde os recursos serão criados |

**Regiões comuns:**
- `us-east-1` — Norte da Virgínia
- `us-west-2` — Oregon
- `sa-east-1` — São Paulo

> As credenciais vêm do `aws configure` configurado anteriormente.

---

### Bloco `resource "aws_instance" "minha_ec2" {}`

```hcl
resource "aws_instance" "minha_ec2" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"
  subnet_id     = "subnet-001c5eab27eb303fd"

  tags = {
    Name = "minha-ec2-terraform"
  }
}
```

Define o recurso que será criado. A estrutura é sempre:

```
resource "tipo_do_recurso" "nome_local" { }
```

| Campo | Descrição |
|---|---|
| `"aws_instance"` | Tipo do recurso — diz ao Terraform que é uma EC2 |
| `"minha_ec2"` | Nome local, usado apenas dentro do código Terraform |
| `ami` | Imagem base da instância (SO). Cada região tem IDs diferentes |
| `instance_type` | Tamanho da máquina. `t2.micro` é o menor e está no free tier |
| `subnet_id` | Subnet (rede) dentro da VPC onde a instância será criada |
| `tags` | Etiquetas para identificar o recurso no console AWS |

> **Como encontrar o AMI correto:** Acesse EC2 > Launch Instance no console e copie o AMI ID da sua região.

---

## Comandos principais

```bash
# Inicializa o projeto e baixa o provider AWS
terraform init

# Mostra o que será criado (sem criar nada)
terraform plan

# Cria a infraestrutura na AWS
terraform apply

# Destrói todos os recursos criados
terraform destroy
```

### Fluxo de uso

```
Escreve main.tf
      ↓
terraform init    → baixa dependências
      ↓
terraform plan    → prévia do que será criado
      ↓
terraform apply   → cria na AWS
      ↓
terraform destroy → remove tudo
```

---

## Erros comuns e soluções

### IncompleteSignature — credenciais inválidas

```
IncompleteSignature: Credential must have exactly 5 slash-delimited elements
```

**Causa:** Secret Access Key incompleta ou colada errada.  
**Solução:** Rode `aws configure` novamente e cole a key com cuidado (deve ter 40 caracteres).

---

### VPCIdNotSpecified — sem VPC padrão

```
api error VPCIdNotSpecified: No default VPC for this user
```

**Causa:** A conta não possui VPC padrão.  
**Solução 1:** Adicionar `subnet_id` no resource com uma subnet existente.

```bash
# Listar subnets disponíveis
aws ec2 describe-subnets --query "Subnets[*].{ID:SubnetId,AZ:AvailabilityZone}" --output table
```

**Solução 2:** Criar uma VPC padrão.

```bash
aws ec2 create-default-vpc
```

---

### Instância "Terminated" não desaparece do console

**Causa:** Comportamento normal da AWS. Instâncias terminadas ficam visíveis por até 1 hora antes de sumirem.  
**Solução:** Aguardar. A instância não gera custo nenhum nesse estado.

---

## Próximos passos sugeridos

| Nível | Tópico |
|---|---|
| 1 | Adicionar **Security Group** (liberar portas SSH e HTTP) |
| 1 | Usar **variáveis** para evitar valores fixos no código |
| 2 | Salvar o **state** do Terraform em um bucket S3 |
| 2 | Criar par de **chaves SSH** para acessar a instância |
| 3 | Subir um servidor web (Nginx) na EC2 |
| 3 | Usar **módulos** do Terraform para reutilizar código |

---

*Documentação gerada durante aprendizado prático de DevOps — Fevereiro/2026*