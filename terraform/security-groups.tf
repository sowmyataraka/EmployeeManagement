
# --------------------------------
# EKS Cluster Security Group
# --------------------------------

resource "aws_security_group" "eks_cluster_sg" {
  name        = "${var.project_name}-eks-cluster-sg"
  description = "Security group for EKS cluster"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-eks-cluster-sg"
  })
}

# --------------------------------
# EKS Worker Node Security Group
# --------------------------------

resource "aws_security_group" "eks_node_sg" {
  name        = "${var.project_name}-eks-node-sg"
  description = "Security group for EKS worker nodes"
  vpc_id      = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-eks-node-sg"
  })
}

# --------------------------------
# Worker Node Communication
# --------------------------------

resource "aws_security_group_rule" "node_to_cluster" {
  type                     = "ingress"
  description              = "Worker nodes to EKS cluster"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_cluster_sg.id
  source_security_group_id = aws_security_group.eks_node_sg.id
}

# --------------------------------
# Cluster to Worker Nodes
# --------------------------------

resource "aws_security_group_rule" "cluster_to_nodes" {
  type                     = "ingress"
  description              = "EKS cluster to worker nodes"
  from_port                = 1025
  to_port                  = 65535
  protocol                 = "tcp"
  security_group_id        = aws_security_group.eks_node_sg.id
  source_security_group_id = aws_security_group.eks_cluster_sg.id
}

# --------------------------------
# Worker Node to Worker Node
# --------------------------------

resource "aws_security_group_rule" "node_to_node" {
  type                     = "ingress"
  description              = "Communication between worker nodes"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  security_group_id        = aws_security_group.eks_node_sg.id
  source_security_group_id = aws_security_group.eks_node_sg.id
}

# --------------------------------
# Worker Node Outbound Access
# --------------------------------

resource "aws_security_group_rule" "node_egress" {
  type              = "egress"
  description       = "Allow worker nodes outbound traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.eks_node_sg.id
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "cluster_egress" {
  type              = "egress"
  description       = "Allow cluster outbound traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  security_group_id = aws_security_group.eks_cluster_sg.id
  cidr_blocks       = ["0.0.0.0/0"]
}
