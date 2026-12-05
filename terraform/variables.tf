variable "project_name" {
    default = "practice-s3-bucket"
}

variable "environment" {
    default = "dev"
}

variable "enable_s3_versioning" {
    default = "true"
}

variable "alert_email" {
    sensitive = true
    default = ""
}
variable "lambda_runtime" {
    default = "python3.12"
}
variable "lambda_timeout" {
    type = number
    default = 11
}
variable "lambda_memory_size" {
    type = number
    default = 128
}
variable "aws_region" {
  default = "us-east-1"
}
variable "log_retention_days" {
  default = 3 
}
variable "metric_namespace" {
 default = "company/s3 statistics"
}
variable "enable_cloudwatch_dashboard" {
  default = true
}
variable "error_threshold" {
  default = 5
}
variable "duration_threshold_ms" {
  default = 1000
}
variable "concurrent_executions_threshold" {
  default = 10
}
variable "log_error_threshold" {
  default = 10
}
variable "enable_no_invocation_alarm" {
  default = true
}
variable "critical_alert_email" {
  default = ""
}
variable "performance_alert_email" {
  default = ""
}
variable "log_alert_email" {
  default = ""
}
variable "upload_bucket_name" {
  default = "uploadedvideobucket001"
}
variable "tags" {
  default = "resource of the dev team"
}
variable "enable_versioning" {
  default = true
}
variable "proccessed_bucket" {
  default = "processedvideobucket002"
}
variable "function_name" {
  default = "lambdaforpractices3bucket"
}
variable "log_group_name" {
 default  = "eventloggroup"
}
variable "error_evaluation_periods" {
  default = 10
}
variable "duration_evaluation_periods" {
  default = 10 
}
variable "throttle_threshold" {
  default = 10
}
variable "min_success_threshold" {
  default = 5
}
variable "log_level" {
  default = "trace"
}