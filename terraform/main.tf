provider "aws" {
  region = "us-east-1"
}

resource "random_id" "suffix" {
  byte_length = 4
}

locals {
    bucket_prefix = "${var.project_name}-${var.environment}"
    upload_bucket_name = "${local.bucket_prefix}-upload-${random_id.suffix.hex}"
    processed_bucket_name = "${local.bucket_prefix}-processed-${random_id.suffix.hex}"
    lambda_function_name = "${var.project_name}-${var.environment}-processor-${random_id.suffix.hex}"

    common_tags = {
        Project     = var.project_name
        Environment = var.environment
        ManagedBy   = "Terraform"
        
    }

}

#lambda layer (pillow)
resource "aws_lambda_layer_version" "pillow_layer" {
  filename   = "${path.module}/pillow_layer.zip"
  layer_name = "${var.project_name}-pillow-layer-${random_id.suffix.hex}"
  compatible_runtimes = ["python3.9"]
  description         = "pillow layer for ${var.project_name} in ${var.environment} environment"
}

# Data source for lambda funtion zip
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file  = "${path.module}/../lambda/lambda_function.py"
  output_path = "${path.module}/lambda_function.zip"
}

#MODULES: sns_notification

module "sns_notification" {
  source = "./modules/sns_notifications"

  project_name = var.project_name
  environment  = var.environment
  tags         = local.common_tags
  critical_alert_email = var.alert_email
  performance_alert_email = var.alert_email
  log_alert_email = var.log_alert_email
}

# MODULES: s3_buckets

module "s3_buckets" {
  source = "./modules/s3_buckets"

  project_name = var.project_name
  environment  = var.environment
  enable_versioning = var.enable_s3_versioning
  upload_bucket_name = local.upload_bucket_name
  processed_bucket_name = local.processed_bucket_name

  tags = local.common_tags
}

module "lambda_function" {
  source = "./modules/lambda_functions"

  function_name = local.lambda_function_name
  handler       = "lambda_function.lambda_handler"
  runtime       = var.lambda_runtime
  timeout       = var.lambda_timeout  
  lambda_memory_size = var.lambda_memory_size
  lambda_zip_path = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  lambda_layers_arn = aws_lambda_layer_version.pillow_layer.arn

# Use actual bucket ARNs from module
  upload_bucket_arn = module.s3_buckets.upload_bucket_arn
  upload_bucket_id = module.s3_buckets.upload_bucket_id
  processed_bucket_arn = module.s3_buckets.processed_bucket_arn
  processed_bucket_id = module.s3_buckets.processed_bucket_id

  aws_region = var.aws_region
  log_retention_days = var.log_retention_days
  log_level = var.log_level
  tags = local.common_tags

}

#lambda function permission for S3 trigger
resource "aws_lambda_permission" "s3_trigger_permission" {
  statement_id  = "AllowS3Trigger"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda_function.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = module.s3_buckets.upload_bucket_arn
}

#s3 bucket notification to trigger lambda function
resource "aws_s3_bucket_notification" "upload_bucket_notification" {
  bucket = module.s3_buckets.upload_bucket_id

  lambda_function {
    lambda_function_arn = module.lambda_function.function_arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.s3_trigger_permission]
}

#cloudwatch metrics

module "cloudwatch_metrics" {
  source = "./modules/cloudwatch_metrics"

  function_name = module.lambda_function.function_name
  log_group_name = module.lambda_function.log_group_name
  metric_namespace = var.metric_namespace
  aws_region = var.aws_region
  enable_cloudwatch_dashboard = var.enable_cloudwatch_dashboard
}


#module clouwatch alarms

module "cloudwatch_alarms" {
  source = "./modules/cloudwatch_alarms"

  function_name                  = module.lambda_function.function_name
  critical_alerts_topic_arn      = module.sns_notification.critical_alerts
  performance_alerts_topic_arn   = module.sns_notification.performance_alerts
  metric_namespace               = var.metric_namespace
  error_evaluation_periods       = var.error_evaluation_periods
  alarm_period                   = 300
  duration_evaluation_periods   = var.duration_evaluation_periods
  min_success_threshold         = var.min_success_threshold


#Alarm thresholds
errors_threshold                 = var.error_threshold
duration_threshold_ms            = var.duration_threshold_ms
throttle_threshold               = var.throttle_threshold
concurrent_executions_threshold  = var.concurrent_executions_threshold

tags = local.common_tags

}







