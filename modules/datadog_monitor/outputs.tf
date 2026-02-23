output "monitor_ids" {
  description = "Map of monitor name to Datadog monitor ID"
  value       = { for k, v in datadog_monitor.this : k => v.id }
}

output "monitor_names" {
  description = "Map of monitor name to Datadog monitor name"
  value       = { for k, v in datadog_monitor.this : k => v.name }
}
