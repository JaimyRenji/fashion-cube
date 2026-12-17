# Get default VPC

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
}
# Create EC2 Instance

resource "aws_instance" "fashion_ec2" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.small"
}
