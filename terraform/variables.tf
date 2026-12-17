variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "instance_name" {
  description = "EC2 instance name"
  type        = string
  default     = "fashion-cube-server"
}

variable "ami_id" {
  description = "Ubuntu AMI ID"
  type        = string
}

variable "my_ip" {
  description = "Your public IP address with CIDR notation"
  type        = string
}
