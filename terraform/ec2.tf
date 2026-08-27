data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "nginx" {
  ami           = data.aws_ssm_parameter.al2023_ami.value
  instance_type = "t3.micro"

  subnet_id = aws_subnet.public_a.id

  vpc_security_group_ids = [
    aws_security_group.nginx.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ec2_ssm.name

  associate_public_ip_address = true

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nginx

              systemctl enable nginx
              systemctl start nginx

              cat > /etc/nginx/conf.d/devops-app.conf <<'NGINX'
              server {
                  listen 80;
                  server_name _;

                  location / {
                      proxy_pass http://${aws_instance.application.private_ip}:8081;
                      proxy_set_header Host $host;
                      proxy_set_header X-Real-IP $remote_addr;
                      proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
                      proxy_set_header X-Forwarded-Proto $scheme;
                  }
              }
              NGINX

              rm -f /etc/nginx/conf.d/default.conf
              nginx -t
              systemctl restart nginx
              EOF

  tags = {
    Name        = "devops-nginx"
    Role        = "nginx"
    Environment = "dev"
    Project     = "DevOps-Project-1"
  }
}

resource "aws_instance" "application" {
  ami           = data.aws_ssm_parameter.al2023_ami.value
  instance_type = "t3.micro"

  subnet_id = aws_subnet.app_a.id

  vpc_security_group_ids = [
    aws_security_group.application.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ec2_ssm.name

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y java-17-amazon-corretto

              mkdir -p /opt/devops-app

              chown -R ec2-user:ec2-user /opt/devops-app

              echo "Application server ready" > /opt/devops-app/status.txt
              EOF

  tags = {
    Name        = "devops-application"
    Role        = "spring-boot"
    Environment = "dev"
    Project     = "DevOps-Project-1"
  }
}
