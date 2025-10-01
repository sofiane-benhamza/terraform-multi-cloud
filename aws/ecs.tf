variable "clusterName" {}

resource "aws_ecs_cluster" "foo" {
  name = var.clusterName

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}