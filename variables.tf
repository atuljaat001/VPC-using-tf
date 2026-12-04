variable "cidr-range" {
  description = "CIDR range for the VPC"
  default     = "10.0.0.0/16"
  type        = string
}

variable "ports" {
  description = "List of ports to allow in the security group"
  type        = list(number)
  default     = [22, 80, 443]
}

variable "name" {
  description = "Name prefix for the resources"
  type        = string
  default     = "atul"
}

variable "public-subnet-cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private-subnet-cidrs" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}