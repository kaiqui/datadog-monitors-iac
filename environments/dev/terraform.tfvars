# environments/dev/terraform.tfvars
# ─────────────────────────────────────────────────────────────────────────────
# DO NOT commit real API keys. Use environment variables or a secrets manager:
#   export TF_VAR_datadog_api_key=$(aws secretsmanager get-secret-value ...)
#   export TF_VAR_datadog_app_key=$(aws secretsmanager get-secret-value ...)
# ─────────────────────────────────────────────────────────────────────────────

environment                = "dev"
repo_name                  = "your-org/datadog-monitors-iac"
enable_kubernetes_monitors = true
