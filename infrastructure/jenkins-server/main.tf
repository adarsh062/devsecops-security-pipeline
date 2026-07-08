# ============================================================
# Jenkins & SonarQube Server — Main Terraform Configuration
# Provisions: IAM Role, VPC, Subnet, Security Group, EC2
# ============================================================

# ----------------------------------------------------------
# IAM Role — Allows Jenkins EC2 to interact with AWS services
# (EKS, ECR, S3 for Terraform state)
# ----------------------------------------------------------
resource "aws_iam_role" "devsecops_jenkins_role" {
  name = "${var.project_name}-jenkins-role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name        = "${var.project_name}-jenkins-role"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "devsecops_jenkins_policy_attachment" {
  role       = aws_iam_role.devsecops_jenkins_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_instance_profile" "devsecops_jenkins_profile" {
  name = "${var.project_name}-jenkins-profile"
  role = aws_iam_role.devsecops_jenkins_role.name
}

# ----------------------------------------------------------
# Networking — VPC, Subnet, Internet Gateway, Route Table
# ----------------------------------------------------------
resource "aws_vpc" "devsecops_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.project_name}-vpc"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_subnet" "devsecops_public_subnet" {
  vpc_id                  = aws_vpc.devsecops_vpc.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  availability_zone       = var.availability_zone

  tags = {
    Name        = "${var.project_name}-public-subnet"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_internet_gateway" "devsecops_igw" {
  vpc_id = aws_vpc.devsecops_vpc.id

  tags = {
    Name        = "${var.project_name}-igw"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_route_table" "devsecops_public_rt" {
  vpc_id = aws_vpc.devsecops_vpc.id

  tags = {
    Name        = "${var.project_name}-public-rt"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_route" "devsecops_internet_route" {
  route_table_id         = aws_route_table.devsecops_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.devsecops_igw.id
}

resource "aws_route_table_association" "devsecops_public_assoc" {
  subnet_id      = aws_subnet.devsecops_public_subnet.id
  route_table_id = aws_route_table.devsecops_public_rt.id
}

# ----------------------------------------------------------
# Security Group — Ports required for Jenkins, SonarQube,
# Docker, and application access
# ----------------------------------------------------------
resource "aws_security_group" "devsecops_jenkins_sg" {
  name        = "${var.project_name}-jenkins-sg"
  description = "Security group for Jenkins + SonarQube server. Allows SSH, HTTP, Jenkins (8080), SonarQube (9000), App (3000)."
  vpc_id      = aws_vpc.devsecops_vpc.id

  ingress = [
    for port in [22, 80, 443, 8080, 9000, 3000] : {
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
    Name        = "${var.project_name}-jenkins-sg"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# ----------------------------------------------------------
# EC2 Instance — Jenkins + SonarQube Server
# The install_jenkins.sh script runs on first boot and
# automatically installs all required tools.
# ----------------------------------------------------------
resource "aws_instance" "jenkins_server" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.devsecops_jenkins_sg.id]
  subnet_id              = aws_subnet.devsecops_public_subnet.id
  user_data              = templatefile("./install_jenkins.sh", {})
  iam_instance_profile   = aws_iam_instance_profile.devsecops_jenkins_profile.name

  root_block_device {
    volume_size = var.volume_size
    volume_type = "gp3"
  }

  tags = {
    Name        = "${var.project_name}-jenkins-server"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
