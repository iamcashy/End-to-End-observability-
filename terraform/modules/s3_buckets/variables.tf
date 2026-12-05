variable "upload_bucket_name" {
  description = "bucket name for the uploaded videos"
}
variable "tags" {
  description = "bucket tags"
}
variable "project_name" {
    description = "the name of the project"
}

variable "environment" {
   description = "the bucket environment to be deployed"
}
variable "enable_versioning" {
  description = "the versioning state of the bucket"
}
variable "processed_bucket_name" {
  description = "the bucket for proccessed video"
}

