variable "cidr-range" {
  description = "CIDR range for the VPC"
  default="10.0.0.0/16"
  type = string
}

variable "ports" {
  description = "List of ports to allow in the security group"
  type        = list(number)
  default     = [22, 80, 443]
}

