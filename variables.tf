variable "datadog_api_key" {
  description = "Datadog API key. Set via TF_VAR_datadog_api_key or secrets manager."
  type        = string
  sensitive   = true
}

variable "datadog_app_key" {
  description = "Datadog Application key. Set via TF_VAR_datadog_app_key or secrets manager."
  type        = string
  sensitive   = true
}

variable "datadog_api_url" {
  description = "Datadog API URL. Override for EU region: https://api.datadoghq.eu/"
  type        = string
  default     = "https://api.datadoghq.com/"
}

variable "environment" {
  description = "Deployment environment (development, release, prod)"
  type        = string
  default     = "production"

  validation {
    condition     = contains(["development", "release", "production"], var.environment)
    error_message = "environment must be one of: development, release, prod."
  }
}

variable "repo_name" {
  description = "Repository name for the managed_by tag (e.g. org/repo)"
  type        = string
  default     = "kaiqui/datadog-monitors-iac"
}

variable "enable_kubernetes_monitors" {
  description = "Enable Kubernetes-specific monitors. Set to false for non-k8s environments."
  type        = bool
  default     = true
}
