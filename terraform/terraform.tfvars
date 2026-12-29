aws_region             = "eu-west-2"
project_name           = "employee-management"
vpc_cidr               = "10.0.0.0/16"
eks_cluster_name       = "employee-management-eks"
eks_node_instance_type = "t3.medium"
eks_desired_size       = 2
eks_min_size           = 1
eks_max_size           = 3