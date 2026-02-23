output "all_monitor_ids" {
  description = "Map de todos os monitors criados: nome -> ID no Datadog"
  value       = module.all_monitors.monitor_ids
}

output "all_monitor_names" {
  description = "Lista de nomes de todos os monitors gerenciados"
  value       = keys(module.all_monitors.monitor_ids)
}

output "monitor_count" {
  description = "Total de monitors gerenciados pelo Terraform"
  value       = length(module.all_monitors.monitor_ids)
}