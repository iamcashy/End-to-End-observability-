variable "function_name" {
  description = "the pratice project function name"
}
variable "aws_region" {
  description = "the region to be deployed"
}
variable "processed_bucket_arn" {
  description = "arn of proccessed bucket"
}
variable "log_retention_days" {
  description = "days to retain log file"
}
variable "upload_bucket_arn" {
  description = "arn of uploaded bucket"
}
variable "handler" {
  description = "handler for lambda"
}
variable "runtime" {
  description = "runtime for lambda"
}
variable "timeout" {
  description = "timecount before timeout"
}
variable "lambda_memory_size" {
  description = "memory size of lambda"
}
variable "lambda_zip_path" {
  description = "local path to the lambda deployment .zip package"
}
variable "lambda_layers_arn" {
  description = "lambda_layer_arn of the function created"
}
variable "source_code_hash" {
  description = "source code hash of the product"
}
variable "upload_bucket_id" {
  description = "bucket id of videos uploaded"
}
variable "processed_bucket_id" {
  description = "bucket id of the videos processed"
}
variable "log_level" {
  description = "level of logs"
}
variable "tags" {
  description = "value"
}

