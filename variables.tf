variable "kusto_scripts" {
  description = <<EOT
Map of kusto_scripts, attributes below
Required:
    - database_id
    - name
Optional:
    - continue_on_errors_enabled
    - force_an_update_when_value_changed
    - principal_permissions_action
    - sas_token
    - sas_token_key_vault_id (with sas_token_key_vault_secret_name, reads sas_token from Key Vault instead)
    - sas_token_key_vault_secret_name (with sas_token_key_vault_id, reads sas_token from Key Vault instead)
    - script_content
    - script_content_key_vault_id (with script_content_key_vault_secret_name, reads script_content from Key Vault instead)
    - script_content_key_vault_secret_name (with script_content_key_vault_id, reads script_content from Key Vault instead)
    - script_level
    - url
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    database_id                          = string
    name                                 = string
    continue_on_errors_enabled           = optional(bool)
    force_an_update_when_value_changed   = optional(string)
    principal_permissions_action         = optional(string)
    sas_token                            = optional(string)
    sas_token_key_vault_id               = optional(string)
    sas_token_key_vault_secret_name      = optional(string)
    script_content                       = optional(string)
    script_content_key_vault_id          = optional(string)
    script_content_key_vault_secret_name = optional(string)
    script_level                         = optional(string)
    url                                  = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        (v.sas_token_key_vault_id == null) == (v.sas_token_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both sas_token_key_vault_id and sas_token_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        (v.script_content_key_vault_id == null) == (v.script_content_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both script_content_key_vault_id and script_content_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        can(regex("^(/[^/]+/[^/]+)+$", v.database_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        v.force_an_update_when_value_changed == null || (length(v.force_an_update_when_value_changed) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        v.url == null || (length(v.url) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        v.sas_token == null || (length(v.sas_token) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        v.script_content == null || (length(v.script_content) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        v.script_level == null || (contains(["Cluster", "Database"], v.script_level))
      )
    ])
    error_message = "must be one of: \"Cluster\", \"Database\""
  }
  validation {
    condition = alltrue([
      for k, v in var.kusto_scripts : (
        v.principal_permissions_action == null || (contains(["RemovePermissionOnScriptCompletion", "RetainPermissionOnScriptCompletion"], v.principal_permissions_action))
      )
    ])
    error_message = "must be one of: \"RemovePermissionOnScriptCompletion\", \"RetainPermissionOnScriptCompletion\""
  }
}

