variable "servers" {
  description = "Map of server configurations keyed by friendly name."
  type = map(object({
    server_type                = string
    location                   = optional(string)
    image                      = string
    ssh_keys                   = optional(list(string), []) # IDs or names.
    keep_disk                  = optional(bool, false)
    iso                        = optional(string) # ID or name.
    rescue                     = optional(string)
    backups                    = optional(bool, false)
    firewall_ids               = optional(list(number), [])
    placement_group_id         = optional(number)
    user_data                  = optional(string)
    labels                     = optional(map(string), {})
    shutdown_before_deletion   = optional(bool, false)
    ignore_remote_firewall_ids = optional(bool, false) # Set to true if a firewall is applied from outside, for example by label selector.
    rebuild_protection         = optional(bool, false)
    delete_protection          = optional(bool, false)

    networks = optional(list(object({
      network_id = optional(number)
      subnet_id  = optional(string)
      ip         = optional(string)
      alias_ips  = optional(list(string), [])
    })), [])

    public_net = optional(object({
      ipv4_enabled = optional(bool, true)
      ipv6_enabled = optional(bool, true)
      ipv4         = optional(number)
      ipv6         = optional(number)
    }))

    timeouts = optional(object({
      create = optional(string)
    }))
  }))
  default = {}

  validation {
    condition = alltrue(flatten([
      for server in values(var.servers) : [
        for network in server.networks : network.network_id != null || network.subnet_id != null
      ]
    ]))
    error_message = "Each network attachment must set at least one of network_id or subnet_id."
  }
}

variable "common_ssh_keys" {
  description = "List of SSH key IDs or names to add to all servers in addition to per-server keys."
  type        = list(string)
  default     = []
}

variable "common_labels" {
  description = "Labels to apply to all servers in addition to per-server labels."
  type        = map(string)
  default     = {}
}

variable "common_firewall_ids" {
  description = "List of firewall IDs to apply to all servers in addition to per-server firewalls."
  type        = list(number)
  default     = []
}
