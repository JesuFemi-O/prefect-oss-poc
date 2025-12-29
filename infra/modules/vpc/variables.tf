variable "name" {
  type        = string
  description = "Name prefix used for tagging and resource naming."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDR blocks."

  validation {
    condition     = length(var.public_subnet_cidrs) > 0
    error_message = "public_subnet_cidrs must contain at least one CIDR block."
  }
}

variable "enable_private_subnets" {
  type        = bool
  description = "Whether to create private subnets."
  default     = false
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDR blocks (used only when enable_private_subnets is true)."
  default     = []

  validation {
    condition     = !var.enable_private_subnets || length(var.private_subnet_cidrs) > 0
    error_message = "private_subnet_cidrs must be set when enable_private_subnets is true."
  }
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Whether to create a NAT Gateway for private subnets."
  default     = false

  validation {
    condition     = !var.enable_nat_gateway || var.enable_private_subnets
    error_message = "enable_nat_gateway requires enable_private_subnets to be true."
  }
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources."
  default     = {}
}
