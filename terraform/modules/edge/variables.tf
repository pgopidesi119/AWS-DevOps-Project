variable "name" {
  description = "Name prefix for edge resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC that contains the ALB and EKS workers"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the internet-facing ALB"
  type        = list(string)
}

variable "node_group_asg_names" {
  description = "EKS managed node group Auto Scaling group names"
  type        = list(string)
}

variable "origin_verify_header" {
  description = "Secret header value accepted by the ALB only from CloudFront"
  type        = string
  sensitive   = true
}
