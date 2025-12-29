variable "aws_region" {
  type        = string
  description = "AWS region to deploy into."
  default     = "us-east-1"
}

variable "name" {
  type        = string
  description = "Name prefix used for tagging and resource naming."
  default     = "prefect-oss"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDR blocks."
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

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
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Whether to create a NAT Gateway for private subnets."
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources."
  default     = {}
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for the Prefect server."
  default     = "t3.medium"
}

variable "root_volume_gb" {
  type        = number
  description = "Size of the root EBS volume in GB."
  default     = 30
}

variable "expose_prefect_ui" {
  type        = bool
  description = "Whether to open the Prefect UI port to admin_cidr."
  default     = false
}

variable "admin_cidr" {
  type        = string
  description = "CIDR allowed to access the Prefect UI when expose_prefect_ui is true."
  default     = "0.0.0.0/32"

  validation {
    condition     = can(regex("^\\d+\\.\\d+\\.\\d+\\.\\d+\\/\\d+$", var.admin_cidr))
    error_message = "admin_cidr must be a valid CIDR block like 1.2.3.4/32."
  }
}

variable "prefect_port" {
  type        = number
  description = "Port for the Prefect UI/API."
  default     = 4200
}

variable "user_data_replace_on_change" {
  type        = bool
  description = "Whether to force instance replacement when user_data changes."
  default     = true
}

variable "prefect_api_url" {
  type        = string
  description = "Prefect API URL used by the worker."
  default     = "http://127.0.0.1:4200/api"
}

variable "work_pool_name" {
  type        = string
  description = "Prefect work pool name."
  default     = "default"
}

variable "work_pool_concurrency" {
  type        = number
  description = "Concurrency limit for the Prefect work pool."
  default     = 10
}
