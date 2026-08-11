data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_security_group" "web_sg" {
  name        = "web-sg-${var.ambiente}"
  description = "Permitir HTTP publico e SSH restrito"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH do meu IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.meu_ip]
  }

  ingress {
    description = "HTTP aberto"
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

  tags = {
    Name     = "sg-web-${var.ambiente}"
    Curso    = "DevSecOps"
    Ambiente = var.ambiente
  }
}

resource "aws_instance" "web" {
  ami = data.aws_ami.amazon_linux_2023.id

  # Variação do tipo de instância pelo workspace
  instance_type = var.ambiente == "prod" ? "t3.micro" : "t2.micro"

  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y httpd
    systemctl enable httpd
    systemctl start httpd
    cat <<HTML > /var/www/html/index.html
    <html>
    <body>
    <h1>Atividade 1 Terraform</h1>
    <p>Aluno: ${var.nome_aluno}</p>
    <p>Turma: ${var.turma_aluno}</p>
    </body>
    </html>
    HTML
  EOF

  tags = {
    Name     = "web-server-${var.ambiente}"
    Curso    = "DevSecOps"
    Ambiente = var.ambiente
  }
}