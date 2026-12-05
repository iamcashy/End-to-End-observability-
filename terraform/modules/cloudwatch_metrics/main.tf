#CLOUD METRICS MODULE
#metrics filter: lambda errors
resource "aws_cloudwatch_log_metric_filter" "lambda_errors" {
  name = "${var.function_name}-error-count"
  log_group_name = var.log_group_name
  pattern = "[timestamp, request_id, level = ERROR*,  ...]"

metric_transformation {
  name = "lambdaErrors"
  namespace = var.metric_namespace
  value = "1"
  default_value = "0"
 }
}

#Metric filter: image processing time
resource "aws_cloudwatch_log_metric_filter" "image_processing_time" {
  name = "${var.function_name}-image-processing-time"
  log_group_name = var.log_group_name
  pattern = "[timestamp, request_id, level = INFO*, message, processing_time=*]"

  metric_transformation {
    name = "imageProcessingTime"
    namespace = var.metric_namespace
    value = "$processing_time"
    unit = "Milliseconds"
    default_value = "0"
  }
}

#Metric filter: successful processes
resource "aws_cloudwatch_log_metric_filter" "successful_processes" {
  name = "${var.function_name}-successful-processes"
  log_group_name = var.log_group_name
  pattern = "\"successfully processed\""

  metric_transformation {
    name = "successfulProcesses"
    namespace = var.metric_namespace
    value = "1"
    default_value = "0"
  }
}

#metric filter: image size
resource "aws_cloudwatch_log_metric_filter" "image_size" {
  name = "${var.function_name}-image-size"
  log_group_name = var.log_group_name
  pattern = "[timestamp, request_id, level,size_key = \"image_size\", message, image_size=*]"

  metric_transformation {
    name = "imageSize"
    namespace = var.metric_namespace
    value = "$image_size"
    unit = "Bytes"
    default_value = "0"
  }
}

#metric filter: s3 access denied
resource "aws_cloudwatch_log_metric_filter" "s3_access_denied" {
  name = "${var.function_name}-s3-access-denied"
  log_group_name = var.log_group_name
  pattern = "\"AccessDenied\""

  metric_transformation {
    name = "s3AccessDenied"
    namespace = var.metric_namespace
    value = "1"
    default_value = "0"
  }
}

#cloudwatch Dashboard
resource "aws_cloudwatch_dashboard" "lambda_monitoring" {
  dashboard_name = "${var.function_name}-dashboard"
  count          = var.enable_cloudwatch_dashboard ? 1 : 0

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", var.function_name, { stat = "Sum", label = "total invocations" }],
            ["AWS/Lambda", "Errors", "FunctionName", var.function_name, { stat = "Sum", label = "total errors" }],
            ["AWS/Lambda", "Throttles", "FunctionName", var.function_name, { stat = "Sum", label = "total throttles" }]
          ]
          view   = "timeSeries"
          stacked = false
          region = var.aws_region
          title  = "Lambda invocations and errors"
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/Lambda", "Duration", "FunctionName", var.function_name, { stat = "Average", label = "average duration" }],
            ["AWS/Lambda", "Duration", "FunctionName", var.function_name, { stat = "p99", label = "p99th percentile duration" }],
            ["AWS/Lambda", "Duration", "FunctionName", var.function_name, { stat = "Maximum", label = "Max duration" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "Lambda Duration"
          period  = 300
          yAxis = {
            left = {
                min=0
            }
          }
          dimensions = {
            functionName = var.function_name
          }
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6
        properties = {
          metrics = [["AWS/Lambda", "ConcurrentExecutions", "FunctionName", var.function_name, { stat = "Maximum", label = "Concurrent Executions" }]]
          view    = "timeSeries"
          period  = 300
          stacked = false
          region  = var.aws_region
          title   = "Concurrent Executions"
          dimensions = {
            FunctionName = var.function_name
          }
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6
        properties = {
          metrics = [
            [var.metric_namespace, "lambdaErrors", { stat = "Sum", label = "log errors" }],
            [var.metric_namespace, "successfulProcesses", { stat = "Sum", label = "successful" }]
          ]

          view    = "timeSeries"
          stacked = false
          period  = 300
          stat    = "Sum"
          region  = var.aws_region
          title   = "Custom metrics: Errors vs Success"
        }
      },
      {
        type   = "metric"
        properties = {
          metrics = [
            [var.metric_namespace, "imageProcessingTime", { stat = "Average", label = "Avg Processing Time" }],
            [var.metric_namespace, "imageProcessingTime", { stat = "Maximum", label = "Max Processing Time" }]
          ]
          view    = "timeSeries"
          stacked = false
          period  = 300
          stat    = "Average"
          region  = var.aws_region
          title   = "Image processing time (ms)"
        }
      },
      {
        type   = "metric"
        properties = {
          metrics = [[var.metric_namespace, "imageSize", { stat = "Average" }]]
          view    = "timeSeries"
          period  = 300
          region  = var.aws_region
          title   = "Image size (bytes)"
          stacked = false
        }
        width = 12
        height=6
        x     =12
        y     =12
      },
      {
        type ="log"
        properties = {
            query  = "SOURCE '${var.log_group_name}'\n| fields @timestamp, @message\n| filter @message like /ERROR/\n|sort @timestamp desc\n| limit 20"
            region = var.aws_region
            title  = "Recent Errors"
        }
        width  = 24
        height = 6
        x      =0
        y      =18
      }
    ]
  })
}


