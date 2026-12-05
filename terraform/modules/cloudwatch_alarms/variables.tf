variable "function_name" {
  description= "the name of the function as specified in the root"
}
variable "error_evaluation_periods" {
  description = "20 seconds"
}
variable "alarm_period" {
  description = "20 seconds"
}
variable "errors_threshold" {
  description = "as set in the root"
}
variable "critical_alerts_topic_arn" {
  description = "arn of the critical alerts"
}
variable "duration_threshold_ms" {
  description = "the duration of the threshold"
}
variable "duration_evaluation_periods" {
  description = "the periods to perform evaluation"
}
variable "throttle_threshold" {
  description = "value"
}
variable "concurrent_executions_threshold" {
  description = "the threshold for concurrent executions"
}
variable "metric_namespace" {
 description = "the namespace of the metric"
}
variable "min_success_threshold" {
  description = "the minnimun threshold before alart goes off"
}
variable "performance_alerts_topic_arn" {
  description = "the arn of the performance alert"
}
variable "tags" {
  description = "set in root"
}