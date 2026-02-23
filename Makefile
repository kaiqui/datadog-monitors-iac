.PHONY: help init plan apply destroy fmt validate

ENV ?= dev

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

init: ## Initialize Terraform for a given ENV (default: dev)
	terraform init -reconfigure

fmt: ## Format all Terraform files
	terraform fmt -recursive

validate: ## Validate Terraform configuration
	terraform validate

plan: ## Plan changes for a given ENV (usage: make plan ENV=prod)
	terraform plan -var-file="environments/$(ENV)/terraform.tfvars"

apply: ## Apply changes for a given ENV (usage: make apply ENV=prod)
	terraform apply -var-file="environments/$(ENV)/terraform.tfvars"

apply-auto: ## Apply without interactive approval (CI use only)
	terraform apply -var-file="environments/$(ENV)/terraform.tfvars" -auto-approve

destroy: ## Destroy all monitors for a given ENV
	@echo "WARNING: This will destroy all monitors in $(ENV). Press Ctrl+C to cancel."
	@sleep 5
	terraform destroy -var-file="environments/$(ENV)/terraform.tfvars"
