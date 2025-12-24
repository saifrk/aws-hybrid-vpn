variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for resource naming and tagging"
  type        = string
  default     = "hybrid-vpc"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

variable "onprem_public_ip" {
  description = "Public IP address of on-premises customer gateway (placeholder for simulation)"
  type        = string
  default     = "203.0.113.10"
}

variable "onprem_cidr" {
  description = "CIDR block of on-premises network"
  type        = string
  default     = "192.168.0.0/16"
}

variable "onprem_asn" {
  description = "BGP ASN for on-premises customer gateway"
  type        = number
  default     = 65000
}

variable "aws_asn" {
  description = "BGP ASN for AWS Virtual Private Gateway"
  type        = number
  default     = 64512
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}

