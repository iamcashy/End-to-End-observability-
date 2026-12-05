variable "function_name" {
  description= "the name of the function as specified in the root"
}
variable "log_group_name" {
 description = "the name of the log group"
}
variable "metric_namespace" {
 description = "namespace of the metric"
}
variable "aws_region" {
  description = "default region set in root"
}
variable "enable_cloudwatch_dashboard" {
  description = "parameter set in root"
}