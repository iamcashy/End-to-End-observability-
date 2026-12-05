# SNS Topic for critical alerts
resource "aws_sns_topic" "critical_alerts" {
  name = "${var.project_name}-${var.environment}-critical-alerts"

  tags = merge(
    var.tags,
    {
        name = "${var.project_name}-${var.environment}-critical-alerts"
        alert_type = "critical"
    }
  )
}

#SNS Topic for performance alerts
resource "aws_sns_topic" "performance_alerts" {
    name = "${var.project_name}-${var.environment}-performance-alerts"

    tags = merge(
        var.tags,
        {
            name = "${var.project_name}-${var.environment}-performance-alerts"
            alert_type = "performance"
        }
    )
}

#SNS Topic for log alerts
resource "aws_sns_topic" "log_alerts" {
    name = "${var.project_name}-${var.environment}-log-alerts"

    tags = merge(
        var.tags,
        {
            name = "${var.project_name}-${var.environment}-log-alerts"
            alert_type = "log"
        }
    )
}


#Email subscription for critical alerts
resource "aws_sns_topic_subscription" "critical_alerts_email" {
    topic_arn = aws_sns_topic.critical_alerts.arn
    protocol  = "email"
    endpoint  = var.critical_alert_email
    count    = var.critical_alert_email != "" ? 1 : 0
}

#Email subscription for performance alerts
resource "aws_sns_topic_subscription" "performance_alerts_email" {
    topic_arn = aws_sns_topic.performance_alerts.arn
    protocol  = "email"
    endpoint  = var.performance_alert_email
    count    = var.performance_alert_email != "" ? 1 : 0
}

#Email subscription for log alerts
resource "aws_sns_topic_subscription" "log_alerts_email" {
    topic_arn = aws_sns_topic.log_alerts.arn
    protocol  = "email"
    endpoint  = var.log_alert_email
    count    = var.log_alert_email != "" ? 1 : 0
}


# SNS Topic policy (allows CloudWatch to publish to the topic)
resource "aws_sns_topic_policy" "critical_alerts_policy" {
  arn    = aws_sns_topic.critical_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action = [
             "SNS:Publish"
        ]
        Resource = aws_sns_topic.critical_alerts.arn
      }
    ]
  })
}

resource "aws_sns_topic_policy" "performance_alerts_policy" {
  arn    = aws_sns_topic.performance_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action = [
             "SNS:Publish"
        ]
        Resource = aws_sns_topic.performance_alerts.arn
      }
    ]
  })
}

resource "aws_sns_topic_policy" "log_alerts_policy" {
  arn    = aws_sns_topic.log_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action = [
             "SNS:Publish"
        ]
        Resource = aws_sns_topic.log_alerts.arn
      }
    ]
  })
}