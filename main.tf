terraform {
  required_version = ">= 1.5.0"

  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = "~> 3.0"
    }
  }

  # Recommended: configure backend per environment
  # backend "s3" {
  #   bucket = "your-tfstate-bucket"
  #   key    = "datadog-monitors/${var.environment}/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "datadog" {
  api_key = var.datadog_api_key
  app_key = var.datadog_app_key
  api_url = var.datadog_api_url
}

# ─────────────────────────────────────────────────────────────────────────────
# Load monitor definitions from JSON files
# ─────────────────────────────────────────────────────────────────────────────

locals {
  monitors_base_path = "${path.module}/monitors"

  # Infrastructure monitors
  cpu_monitors        = jsondecode(file("${local.monitors_base_path}/infrastructure/cpu/monitors.json"))
  memory_monitors     = jsondecode(file("${local.monitors_base_path}/infrastructure/memory/monitors.json"))
  disk_monitors       = jsondecode(file("${local.monitors_base_path}/infrastructure/disk/monitors.json"))
  kubernetes_monitors = jsondecode(file("${local.monitors_base_path}/infrastructure/kubernetes/monitors.json"))

  # Application monitors
  latency_monitors    = jsondecode(file("${local.monitors_base_path}/application/latency/monitors.json"))
  error_rate_monitors = jsondecode(file("${local.monitors_base_path}/application/error_rate/monitors.json"))
  traffic_monitors    = jsondecode(file("${local.monitors_base_path}/application/traffic/monitors.json"))

  # Global tags applied to every monitor
  global_tags = [
    "env:${var.environment}",
    "managed_by:terraform",
    "repo:${var.repo_name}",
  ]
}

# ─────────────────────────────────────────────────────────────────────────────
# Infrastructure monitors
# ─────────────────────────────────────────────────────────────────────────────

module "cpu_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.cpu_monitors
  global_tags = local.global_tags
}

module "memory_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.memory_monitors
  global_tags = local.global_tags
}

module "disk_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.disk_monitors
  global_tags = local.global_tags
}

module "kubernetes_monitors" {
  source      = "./modules/datadog_monitor"
  count       = var.enable_kubernetes_monitors ? 1 : 0
  monitors    = local.kubernetes_monitors
  global_tags = local.global_tags
}

# ─────────────────────────────────────────────────────────────────────────────
# Application monitors
# ─────────────────────────────────────────────────────────────────────────────

module "latency_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.latency_monitors
  global_tags = local.global_tags
}

module "error_rate_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.error_rate_monitors
  global_tags = local.global_tags
}

module "traffic_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.traffic_monitors
  global_tags = local.global_tags
}
