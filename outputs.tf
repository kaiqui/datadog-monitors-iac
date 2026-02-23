output "cpu_monitor_ids" {
  description = "IDs of CPU monitors"
  value       = module.cpu_monitors.monitor_ids
}

output "memory_monitor_ids" {
  description = "IDs of Memory monitors"
  value       = module.memory_monitors.monitor_ids
}

output "disk_monitor_ids" {
  description = "IDs of Disk monitors"
  value       = module.disk_monitors.monitor_ids
}

output "kubernetes_monitor_ids" {
  description = "IDs of Kubernetes monitors"
  value       = var.enable_kubernetes_monitors ? module.kubernetes_monitors[0].monitor_ids : {}
}

output "latency_monitor_ids" {
  description = "IDs of Latency monitors"
  value       = module.latency_monitors.monitor_ids
}

output "error_rate_monitor_ids" {
  description = "IDs of Error Rate monitors"
  value       = module.error_rate_monitors.monitor_ids
}

output "traffic_monitor_ids" {
  description = "IDs of Traffic monitors"
  value       = module.traffic_monitors.monitor_ids
}

output "all_monitor_ids" {
  description = "Flat map of all monitor names to IDs"
  value = merge(
    module.cpu_monitors.monitor_ids,
    module.memory_monitors.monitor_ids,
    module.disk_monitors.monitor_ids,
    var.enable_kubernetes_monitors ? module.kubernetes_monitors[0].monitor_ids : {},
    module.latency_monitors.monitor_ids,
    module.error_rate_monitors.monitor_ids,
    module.traffic_monitors.monitor_ids,
  )
}
