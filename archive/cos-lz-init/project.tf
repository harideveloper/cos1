resource "google_project_service" "enable-apis" {
  for_each                   = toset(var.enabled_apis)
  service                    = each.key
  project                    = var.project_id
  disable_dependent_services = true
}
