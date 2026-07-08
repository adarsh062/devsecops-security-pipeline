# ============================================================
# Monitoring Server — Main Terraform Configuration
# Provisions: EC2 Instance with Prometheus, Grafana, Node Exporter
# ============================================================

resource "aws_instance" "monitoring_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.monitoring_server_sg.id]
  user_data              = templatefile("./install.sh", {})

  root_block_device {
    volume_size = var.volume_size
    volume_type = "gp3"
  }

  tags = {
    Name        = "${var.project_name}-monitoring-server"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# ----------------------------------------------------------
# Security Group — Ports for Prometheus (9090), Node Exporter
# (9100), and Grafana (3000)
# ----------------------------------------------------------
resource "aws_security_group" "monitoring_server_sg" {
  name        = "${var.project_name}-monitoring-sg"
  description = "Security group for monitoring server. Allows SSH, HTTP, Prometheus (9090), Node Exporter (9100), Grafana (3000)."

  ingress = [
    for port in [22, 80, 443, 9090, 9100, 3000] : {
      description      = "Allow inbound on port ${port}"
      from_port        = port
      to_port          = port
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = []
      prefix_list_ids  = []
      security_groups  = []
      self             = false
    }
  ]

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name        = "${var.project_name}-monitoring-sg"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
