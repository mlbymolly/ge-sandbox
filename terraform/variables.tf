variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "mdepew-sandbox-488610"
}

variable "project_number" {
  description = "GCP project number"
  type        = string
  default     = "397540963722"
}

variable "region" {
  description = "Default GCP region"
  type        = string
  default     = "us-central1"
}

variable "pool_id" {
  description = "Workload Identity Pool ID"
  type        = string
  default     = "gemini-wif-pool"
}

variable "provider_id" {
  description = "Workload Identity Pool Provider ID"
  type        = string
  default     = "github-provider"
}

variable "github_org" {
  description = "GitHub org or user that is allowed to authenticate (e.g. 'my-org' or 'myuser')"
  type        = string
}

variable "github_repo" {
  description = "Specific GitHub repo allowed to authenticate, or '*' for any repo in the org"
  type        = string
  default     = "*"
}

variable "service_account_id" {
  description = "Service account ID that will impersonate to call Gemini"
  type        = string
  default     = "gemini-enterprise-sa"
}
