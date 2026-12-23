terraform {
  required_version = ">= 1.10.0"
  required_providers {
    restapi = {
      source  = "Mastercard/restapi"
      version = "3.0.1"
    }
    github = {
      source  = "integrations/github"
      version = "6.7.3"
    }
  }
}
provider "github" {
  owner = var.github_owner
}

variable "rest_token" {
  type      = string
  sensitive = true
  ephemeral = true
}
provider "restapi" {
  uri = "https://api.github.com"
  headers = {
    Authorization = "Bearer ${var.rest_token}"
    Accept        = "application/vnd.github+json"
  }
}
