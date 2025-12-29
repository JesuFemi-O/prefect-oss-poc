variable "name" {
  type        = string
  description = "Name prefix used for tagging and resource naming."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID for the instance and security group."
}

variable "public_subnet_id" {
  type        = string
  description = "Public subnet ID to launch the instance in."
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for the Prefect server."
}

variable "root_volume_gb" {
  type        = number
  description = "Size of the root EBS volume in GB."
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
}

variable "prefect_port" {
  type        = number
  description = "Port for the Prefect UI/API."
  default     = 4200
}

variable "prefect_api_url" {
  type        = string
  description = "Prefect API URL used by the worker."
}

variable "work_pool_name" {
  type        = string
  description = "Prefect work pool name."
}

variable "work_pool_concurrency" {
  type        = number
  description = "Concurrency limit for the Prefect work pool."
}

variable "user_data_replace_on_change" {
  type        = bool
  description = "Whether to force instance replacement when user_data changes."
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources."
  default     = {}
}
