
# --------------------------------
# Amazon ECR Repository
# --------------------------------

resource "aws_ecr_repository" "employee_management" {
  name                 = "${var.project_name}-repository"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-ecr"
  })
}

# --------------------------------
# ECR Lifecycle Policy
# --------------------------------

resource "aws_ecr_lifecycle_policy" "employee_management" {
  repository = aws_ecr_repository.employee_management.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep the latest 10 images"

        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }

        action = {
          type = "expire"
        }
      }
    ]
  })
}
