terraform {
  required_version = ">= 1.5.0"

  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = "~> 3.0"
    }
  }
}

provider "datadog" {
  api_key = var.datadog_api_key
  app_key = var.datadog_app_key
  api_url = var.datadog_api_url
}

# ─────────────────────────────────────────────────────────────────────────────
# Descoberta automática de todos os monitors.json no diretório monitors/
# Funciona para qualquer quantidade de categorias, apps ou serviços.
#
# Estrutura esperada (qualquer profundidade):
#   monitors/
#     infrastructure/cpu/monitors.json
#     infrastructure/memory/monitors.json
#     application/my-service/monitors.json
#     application/another-service/monitors.json
#     ...
# ─────────────────────────────────────────────────────────────────────────────

locals {
  # Encontra todos os arquivos monitors.json recursivamente
  monitor_files = fileset("${path.module}/monitors", "**/monitors.json")

  # Lê e faz merge de todos os JSONs em uma única lista flat
  all_monitors = flatten([
    for f in local.monitor_files :
    jsondecode(file("${path.module}/monitors/${f}"))
  ])

  global_tags = [
    "env:${var.environment}",
    "managed_by:terraform",
    "repo:${var.repo_name}",
  ]
}

# ─────────────────────────────────────────────────────────────────────────────
# Um único módulo cria todos os monitors descobertos
# ─────────────────────────────────────────────────────────────────────────────

module "all_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.all_monitors
  global_tags = local.global_tags
}
