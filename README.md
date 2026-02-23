# datadog-monitors-iac

> Terraform IaC for Datadog monitors — enterprise-grade, idempotent, zero-toil.

## Structure

```
datadog-monitors-iac/
├── main.tf                          # Root: provider + module wiring
├── variables.tf                     # Root variables
├── outputs.tf                       # Monitor IDs exposed as outputs
├── Makefile                         # Developer shortcuts
│
├── modules/
│   └── datadog_monitor/             # Reusable module (loop over JSON definitions)
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── monitors/                        # Monitor definitions as JSON
│   ├── infrastructure/
│   │   ├── cpu/monitors.json
│   │   ├── memory/monitors.json
│   │   ├── disk/monitors.json
│   │   └── kubernetes/monitors.json
│   └── application/
│       ├── latency/monitors.json
│       ├── error_rate/monitors.json
│       └── traffic/monitors.json
│
└── environments/
    ├── dev/terraform.tfvars
    ├── staging/terraform.tfvars
    └── prod/terraform.tfvars
```

## Design Principles

| Principle | How |
|-----------|-----|
| **Idempotent** | Terraform state tracks every resource; re-runs produce no drift |
| **Configurable** | JSON files = single source of truth per monitor category |
| **No UI toil** | One `make apply` replaces manual Datadog UI clicks |
| **Env-aware** | `terraform.tfvars` per environment; global tags auto-injected |
| **Extensible** | Add a new category by dropping a JSON + wiring one module block |
| **Secure** | API keys never in code; injected via env vars or secrets manager |

## Quick Start

```bash
# 1. Export credentials (never commit these)
export TF_VAR_datadog_api_key="<your-api-key>"
export TF_VAR_datadog_app_key="<your-app-key>"

# 2. Init
make init

# 3. Plan (default env = dev)
make plan ENV=dev

# 4. Apply
make apply ENV=dev
```

## Adding a New Monitor

1. Open the relevant `monitors/<category>/monitors.json`
2. Append a new JSON object following the existing schema
3. Run `make plan ENV=<env>` to preview
4. Run `make apply ENV=<env>` to deploy

No Terraform code changes required — the module picks up new entries automatically.

## Adding a New Category

1. Create `monitors/<category>/monitors.json`
2. In `main.tf`, add:
```hcl
locals {
  my_new_monitors = jsondecode(file("${local.monitors_base_path}/<category>/monitors.json"))
}

module "my_new_monitors" {
  source      = "./modules/datadog_monitor"
  monitors    = local.my_new_monitors
  global_tags = local.global_tags
}
```
3. Optionally expose IDs in `outputs.tf`

## Monitor JSON Schema

```jsonc
[
  {
    "name": "[Category][Type] Human readable name - {{template_var}}",
    "type": "metric alert",          // or "query alert", "service check"
    "query": "avg(last_5m):...",
    "message": "Runbook-style message with @mentions",
    "thresholds": {
      "warning": 70,
      "critical": 85,
      "warning_recovery": 65,        // optional
      "critical_recovery": 80        // optional
    },
    "notify_no_data": false,
    "no_data_timeframe": 10,         // minutes
    "require_full_window": false,
    "evaluation_delay": 60,          // seconds, optional
    "renotify_interval": 0,
    "tags": ["category:infra", "team:sre"],
    "priority": 2                    // 1 (critical) to 5 (low)
  }
]
```

## Credentials

**Never** store API keys in `.tfvars` files committed to git.

Recommended approaches:
- **CI/CD**: inject as masked environment variables (`TF_VAR_datadog_api_key`)
- **Local dev**: use `direnv` with an `.envrc` (add to `.gitignore`)
- **Production**: pull from AWS Secrets Manager / Vault in your pipeline
