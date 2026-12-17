# IAM Role for EC2

resource "aws_iam_role" "ec2_role" {

  name = "fashion-cube-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Allow EC2 to communicate with SSM

resource "aws_iam_role_policy_attachment" "ssm_policy" {

  role = aws_iam_role.ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Allow EC2 to pull images from ECR

resource "aws_iam_role_policy" "ecr_pull" {

  name = "fashion-cube-ecr-pull"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },

      {
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ]

        Resource = "arn:aws:ecr:ap-south-1:406194433052:repository/demo"
      }

    ]
  })
}

# Create Instance Profile

resource "aws_iam_instance_profile" "ec2_profile" {

  name = "fashion-cube-ec2-profile"

  role = aws_iam_role.ec2_role.name
}
