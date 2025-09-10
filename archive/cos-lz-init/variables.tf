### Variables 
variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type    = string
  description = "Google Cloud Region for GKE Hosting"
}

variable "enabled_apis" {
  type        = list(string)
  description = "List of APIs to enable in seed project"
}

variable "application" {
  type    = string
  description = "Name of application or usecase, will be appended to the resource names"
}