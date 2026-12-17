output "instance_id" {

  description = "EC2 Instance ID"

  value = aws_instance.fashion_ec2.id
}

output "public_ip" {

  description = "EC2 Public IP"

  value = aws_instance.fashion_ec2.public_ip
}

output "instance_public_dns" {

  description = "EC2 Public DNS"

  value = aws_instance.fashion_ec2.public_dns
}

output "security_group_id" {

  description = "Security Group ID"

  value = aws_security_group.fashion_sg.id
}
