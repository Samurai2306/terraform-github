resource "github_repository" "lab" {
  name        = "devops-terraform-lab"
  description = "Managed by Terraform"
  visibility  = "public"
  auto_init   = true
  has_issues  = true
}
output "repository_url" {
  value = github_repository.lab.html_url
}
locals {
  reviews_path = "/repos/${var.github_owner}/${github_repository.lab.name}/branches/main/protection/required_pull_request_reviews"
}
resource "restapi_object" "main" {
  update_data   = jsonencode({ dismiss_stale_reviews = true, required_approving_review_count = 1 })
  path          = local.reviews_path
  object_id     = "main"
  create_method = "PATCH"
  update_method = "PATCH"
  read_path     = local.reviews_path
  update_path   = local.reviews_path
  destroy_path  = local.reviews_path
  data = jsonencode({
    url                             = "https://api.github.com${local.reviews_path}"
    require_code_owner_reviews      = false
    require_last_push_approval      = false
    dismiss_stale_reviews           = true
    required_approving_review_count = 1
  })
}
resource "github_repository_collaborator" "reviewer" {
  repository = github_repository.lab.name
  username   = var.collaborator_login
  permission = "push"
}
resource "github_repository_webhook" "events" {
  repository = github_repository.lab.name
  active     = false
  events     = ["issues", "pull_request"]
  configuration {
    url          = var.webhook_url
    content_type = "json"
    insecure_ssl = false
  }
}
