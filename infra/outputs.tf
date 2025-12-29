output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of private subnets (empty if disabled)."
  value       = module.vpc.private_subnet_ids
}

output "prefect_instance_id" {
  description = "ID of the Prefect EC2 instance."
  value       = module.prefect_ec2.instance_id
}

output "prefect_private_ip" {
  description = "Private IP of the Prefect EC2 instance."
  value       = module.prefect_ec2.private_ip
}
