variable "monitors" {
  description = "List of monitor configurations loaded from JSON files"
  type        = any
}

variable "global_tags" {
  description = "Global tags applied to all monitors"
  type        = list(string)
  default     = []
}
