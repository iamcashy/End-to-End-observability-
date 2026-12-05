resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
    alarm_name              = "${var.function_name}-high-error-rate"
    comparison_operator     = "GreaterThanThreshold"
    evaluation_periods      = var.error_evaluation_periods
    metric_name             = "Errors"
    namespace               = "AWS/Lambda"
    period                  = var.alarm_period
    statistic               = "Sum"
    threshold               = var.errors_threshold
    alarm_description       = "Triggers when Lambda function has more than ${var.errors_threshold} errors"
    actions_enabled         = true
    alarm_actions           = [var.critical_alerts_topic_arn]
    ok_actions              = [var.critical_alerts_topic_arn]

    dimensions = {
      functionName = var.function_name
    }
  
}

#Alarm: Lamnda duration (timeout warning)

resource "aws_cloudwatch_metric_alarm" "Lambda_duration" {
  alarm_name              = "${var.function_name}-high-duration"
    comparison_operator     = "GreaterThanThreshold"
    evaluation_periods      = var.duration_evaluation_periods
    metric_name             = "Duration"
    namespace               = "AWS/Lambda"
    period                  = var.alarm_period
    statistic               = "Average"
    threshold               = var.duration_threshold_ms
    alarm_description       = "Triggers when Lambda duration exceeds ${var.duration_threshold_ms} errors"
    actions_enabled         = true
    alarm_actions           = [var.critical_alerts_topic_arn]
    ok_actions              = [var.critical_alerts_topic_arn]

    dimensions = {
      functionName = var.function_name
    }
}

resource "aws_cloudwatch_metric_alarm" "Lambda_throttles" {
  alarm_name              = "${var.function_name}-throttles"
    comparison_operator     = "GreaterThanThreshold"
    evaluation_periods      = var.duration_evaluation_periods
    metric_name             = "Throttles"
    namespace               = "AWS/Lambda"
    period                  = var.alarm_period
    statistic               = "Sum"
    threshold               = var.throttle_threshold
    alarm_description       = "Triggers when Lambda function is throttled ${var.throttle_threshold} errors"
    actions_enabled         = true
    alarm_actions           = [var.critical_alerts_topic_arn]
    ok_actions              = [var.critical_alerts_topic_arn]

    dimensions = {
      functionName = var.function_name
    }
}

resource "aws_cloudwatch_metric_alarm" "concurrent_executions" {
    alarm_name              = "${var.function_name}-throttles"
    comparison_operator     = "GreaterThanThreshold"
    evaluation_periods      = var.duration_evaluation_periods
    metric_name             = "ConCurrentExecutions"
    namespace               = "AWS/Lambda"
    period                  = var.alarm_period
    statistic               = "Maximum"
    threshold               = var.concurrent_executions_threshold
    alarm_description       = "Triggers when concurrent executions exceeds ${var.concurrent_executions_threshold}"
    actions_enabled         = true
    alarm_actions           = [var.critical_alerts_topic_arn]


    dimensions = {
      functionName = var.function_name
    }
}

resource "aws_cloudwatch_metric_alarm" "low_success_rate" {
    alarm_name              = "${var.function_name}-low_success_rate"
    comparison_operator     = "LessThanThreshold"
    evaluation_periods      = 2
    metric_name             ="successfulProcesses"
    namespace               = var.metric_namespace
    period                  = 300
    statistic               = "Maximum"
    threshold               = var.min_success_threshold
    alarm_description       = "Triggers when successful image processes are below${var.min_success_threshold}"
    actions_enabled         = true
    alarm_actions           = [var.performance_alerts_topic_arn]
    treat_missing_data      = "notBreaching"


    tags = merge(
        var.tags,
        {
            name       = "${var.function_name}-success-rate-alarm"
            severity   = "Warning"
        
        }
    )
}





