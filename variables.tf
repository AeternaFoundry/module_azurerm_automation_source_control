variable "automation_source_controls" {
  description = <<EOT
Map of automation_source_controls, attributes below
Required:
    - automation_account_id
    - folder_path
    - name
    - repository_url
    - source_control_type
    - security (block):
        - refresh_token (optional)
        - token (required)
        - token_type (required)
Optional:
    - automatic_sync
    - branch
    - description
    - publish_runbook_enabled
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    automation_account_id   = string
    folder_path             = string
    name                    = string
    repository_url          = string
    source_control_type     = string
    automatic_sync          = optional(bool)
    branch                  = optional(string)
    description             = optional(string)
    publish_runbook_enabled = optional(bool)
    security = object({
      refresh_token = optional(string)
      token         = string
      token_type    = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        can(regex("^(/[^/]+/[^/]+)+$", v.automation_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        length(trimspace(v.name)) > 0
      )
    ])
    error_message = "must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        length(v.repository_url) >= 0 && length(v.repository_url) <= 2000
      )
    ])
    error_message = "must be between 0 and 2000 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        v.branch == null || (length(v.branch) >= 0 && length(v.branch) <= 255)
      )
    ])
    error_message = "must be between 0 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        length(v.folder_path) >= 0 && length(v.folder_path) <= 255
      )
    ])
    error_message = "must be between 0 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        contains([for v in ["GitHub", "VsoGit", "VsoTfvc"] : lower(v)], lower(v.source_control_type))
      )
    ])
    error_message = "must be one of: \"GitHub\", \"VsoGit\", \"VsoTfvc\""
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        length(v.security.token) >= 0 && length(v.security.token) <= 1024
      )
    ])
    error_message = "must be between 0 and 1024 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        v.security.refresh_token == null || (length(v.security.refresh_token) >= 0 && length(v.security.refresh_token) <= 1024)
      )
    ])
    error_message = "must be between 0 and 1024 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_source_controls : (
        contains(["Oauth", "PersonalAccessToken"], v.security.token_type)
      )
    ])
    error_message = "must be one of: \"Oauth\", \"PersonalAccessToken\""
  }
}

