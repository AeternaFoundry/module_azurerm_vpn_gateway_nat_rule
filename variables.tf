variable "vpn_gateway_nat_rules" {
  description = <<EOT
Map of vpn_gateway_nat_rules, attributes below
Required:
    - name
    - vpn_gateway_id
Optional:
    - ip_configuration_id
    - mode
    - type
    - external_mapping (block):
        - address_space (required)
        - port_range (optional)
    - internal_mapping (block):
        - address_space (required)
        - port_range (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                = string
    vpn_gateway_id      = string
    ip_configuration_id = optional(string)
    mode                = optional(string)
    type                = optional(string)
    external_mapping = optional(list(object({
      address_space = string
      port_range    = optional(string)
    })))
    internal_mapping = optional(list(object({
      address_space = string
      port_range    = optional(string)
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        can(regex("^(/[^/]+/[^/]+)+$", v.vpn_gateway_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        v.external_mapping == null || alltrue([for item in v.external_mapping : (item.port_range == null || (length(item.port_range) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        v.internal_mapping == null || alltrue([for item in v.internal_mapping : (item.port_range == null || (length(item.port_range) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        v.ip_configuration_id == null || (contains(["Instance0", "Instance1"], v.ip_configuration_id))
      )
    ])
    error_message = "must be one of: \"Instance0\", \"Instance1\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        v.mode == null || (contains(["EgressSnat", "IngressSnat"], v.mode))
      )
    ])
    error_message = "must be one of: \"EgressSnat\", \"IngressSnat\""
  }
  validation {
    condition = alltrue([
      for k, v in var.vpn_gateway_nat_rules : (
        v.type == null || (contains(["Dynamic", "Static"], v.type))
      )
    ])
    error_message = "must be one of: \"Dynamic\", \"Static\""
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

