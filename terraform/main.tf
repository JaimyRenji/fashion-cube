
# Get default VPC
backend "s3" {
    bucket       = "fashion-cube-terraform-state-406194433052"
    key          = "fashion-cube/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
}

data "aws_vpc" "default" {
  default = true
}

# Get a subnet

data "aws_subnet" "default" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = "${var.aws_region}a"
}

# Create Security Group

resource "aws_security_group" "fashion_sg" {

  name        = "fashion-cube-sg"
  description = "Security group for Fashion Cube"

  vpc_id = data.aws_vpc.default.id

  # HTTP access

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH access - restricted to your IP

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound traffic

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "fashion-cube-sg"
  }
}

# Get Ubuntu 24.04 AMI

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Create EC2 Instance

resource "aws_instance" "fashion_ec2" {

  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.small"

  subnet_id              = data.aws_subnet.default.id
  vpc_security_group_ids = [aws_security_group.fashion_sg.id]

  iam_instance_profile = "ec2ecrrole"

  user_data = <<-EOF
    #!/bin/bash
    set -eux

    apt-get update -y

    # Install Docker
    apt-get install -y docker.io docker-compose-v2

    systemctl enable docker
    systemctl start docker

    # Install AWS CLI v2
    apt-get install -y curl unzip

    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
      -o "/tmp/awscliv2.zip"

    unzip /tmp/awscliv2.zip -d /tmp
    /tmp/aws/install

    # Install SSM Agent
    snap install amazon-ssm-agent --classic
    snap start amazon-ssm-agent

  EOF

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  tags = {
    Name = "fashion-cube-ec2"
  }
}
