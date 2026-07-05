variable "github_user" {
  description = "GitHub username for Atlantis bot account"
  type        = string
}

variable "github_owner" {
  description = "GitHub organization or user that owns the repositories"
  type        = string
}

variable "github_token" {
  description = "GitHub personal access token for Atlantis bot"
  type        = string
  sensitive   = true
}

variable "repo_allowlist" {
  description = "List of repos Atlantis is allowed to manage (e.g. github.com/org/repo)"
  type        = list(string)
  default     = ["github.com/YOUR_ORG/*"]
}
