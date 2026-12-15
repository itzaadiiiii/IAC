output "rds_name" {
  description = "Name of the RDS instance"
  value       = aws_db_instance.this.id
}

output "rds_endpoint" {
  description = "Endpoint of the RDS instance"
  value       = aws_db_instance.this.endpoint
}
output "rds_port" {
  description = "Port of the RDS instance"
  value       = aws_db_instance.this.port
}

output "rds_username" {
  description = "Username of the RDS instance"
  value       = aws_db_instance.this.username
}

output "rds_engine" {
  description = "Engine of the RDS instance"
  value       = aws_db_instance.this.engine
}

output "rds_engine_version" {
  description = "Engine version of the RDS instance"
  value       = aws_db_instance.this.engine_version
}

output "rds_instance_class" {
  description = "Instance class of the RDS instance"
  value       = aws_db_instance.this.instance_class
}

output "rds_allocated_storage" {
  description = "Allocated storage of the RDS instance"
  value       = aws_db_instance.this.allocated_storage
}

output "rds_parameter_group_name" {
  description = "Parameter group name of the RDS instance"
  value       = aws_db_instance.this.parameter_group_name
}

output "rds_subnet_group_name" {
  description = "Subnet group name of the RDS instance"
  value       = aws_db_instance.this.db_subnet_group_name
}

output "rds_vpc_security_group_ids" {
  description = "VPC security group IDs of the RDS instance"
  value       = aws_db_instance.this.vpc_security_group_ids
}

output "rds_multi_az" {
  description = "Multi-AZ deployment of the RDS instance"
  value       = aws_db_instance.this.multi_az
}

output "rds_storage_type" {
  description = "Storage type of the RDS instance"
  value       = aws_db_instance.this.storage_type
}

output "rds_backup_retention_period" {
  description = "Backup retention period of the RDS instance"
  value       = aws_db_instance.this.backup_retention_period
}

output "rds_backup_window" {
  description = "Backup window of the RDS instance"
  value       = aws_db_instance.this.backup_window
}

output "rds_maintenance_window" {
  description = "Maintenance window of the RDS instance"
  value       = aws_db_instance.this.maintenance_window
}

output "rds_storage_encrypted" {
  description = "Storage encryption of the RDS instance"
  value       = aws_db_instance.this.storage_encrypted
}

output "rds_kms_key_id" {
  description = "KMS key ID of the RDS instance"
  value       = aws_db_instance.this.kms_key_id
}

output "rds_performance_insights_enabled" {
  description = "Performance insights enabled of the RDS instance"
  value       = aws_db_instance.this.performance_insights_enabled
}

output "rds_performance_insights_kms_key_id" {
  description = "Performance insights KMS key ID of the RDS instance"
  value       = aws_db_instance.this.performance_insights_kms_key_id
}

output "rds_deletion_protection" {
  description = "Deletion protection of the RDS instance"
  value       = aws_db_instance.this.deletion_protection
}

output "rds_publicly_accessible" {
  description = "Publicly accessible of the RDS instance"
  value       = aws_db_instance.this.publicly_accessible
}

output "rds_tags" {
  description = "Tags of the RDS instance"
  value       = aws_db_instance.this.tags
}

output "rds_availability_zone" {
  description = "Availability zone of the RDS instance"
  value       = aws_db_instance.this.availability_zone
}

output "rds_subnet_ids" {
  description = "Subnet IDs of the RDS instance"
  value       = aws_db_instance.this.db_subnet_group.subnet_ids
}

output "rds_vpc_id" {
  description = "VPC ID of the RDS instance"
  value       = aws_db_instance.this.db_subnet_group.vpc_id
}

output "rds_security_group_ids" {
  description = "Security group IDs of the RDS instance"
  value       = aws_db_instance.this.db_subnet_group.vpc_security_group_ids
}

output "rds_endpoint_address" {
  description = "Endpoint address of the RDS instance"
  value       = aws_db_instance.this.endpoint
}

output "rds_endpoint_port" {
  description = "Endpoint port of the RDS instance"
  value       = aws_db_instance.this.port
}

