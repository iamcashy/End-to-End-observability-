output "critical_alerts" {
  value = aws_sns_topic.critical_alerts.arn
}

output "performance_alerts" {
  value = aws_sns_topic.performance_alerts.arn
}
