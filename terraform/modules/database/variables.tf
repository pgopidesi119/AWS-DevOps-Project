variable "name" {
  description = "Name prefix for database resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC that contains the database"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the database subnet group"
  type        = list(string)
}

variable "allowed_security_group_id" {
  description = "Security group allowed to connect to PostgreSQL"
  type        = string
}

variable "database_name" {
  description = "Initial PostgreSQL database name"
  type        = string
}

variable "instance_class" {
  description = "RDS PostgreSQL instance class"
  type        = string
}

variable "deletion_protection" {
  description = "Protect the database from accidental deletion"
  type        = bool
}
