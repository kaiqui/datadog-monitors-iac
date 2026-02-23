terraform {
  required_providers {
    datadog = {
      source  = "DataDog/datadog"
      version = "~> 3.0"
    }
  }
}

resource "datadog_monitor" "this" {
  for_each = { for m in var.monitors : m.name => m }

  name    = each.value.name
  type    = each.value.type
  message = each.value.message

  query = each.value.query

  monitor_thresholds {
    warning  = try(each.value.thresholds.warning, null)
    critical = try(each.value.thresholds.critical, null)

    warning_recovery  = try(each.value.thresholds.warning_recovery, null)
    critical_recovery = try(each.value.thresholds.critical_recovery, null)
  }

  include_tags        = try(each.value.include_tags, true)
  notify_no_data      = try(each.value.notify_no_data, false)
  no_data_timeframe   = try(each.value.no_data_timeframe, 10)
  renotify_interval   = try(each.value.renotify_interval, 0)
  require_full_window = try(each.value.require_full_window, false)
  evaluation_delay    = try(each.value.evaluation_delay, null)
  new_host_delay      = try(each.value.new_host_delay, 300)
  timeout_h           = try(each.value.timeout_h, 0)
  priority            = try(each.value.priority, null)

  tags = concat(
    var.global_tags,
    try(each.value.tags, [])
  )
}
