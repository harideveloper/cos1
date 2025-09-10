### LZ Init Resources

# Service Account : Service account to create required project bootstrap
resource "google_service_account" "admin-sa" {
  account_id   = "admin-sa"
  display_name = "admin-sa"
  project      = var.project_id
}


resource "google_project_iam_member" "admin-sa-roles" {
  # Specify the project where the service account will be used
  project = var.project_id
  role    = "roles/iam.serviceAccountAdmin" # Allows creating and managing service accounts
  member  = "serviceAccount:${google_service_account.admin-sa.email}"
}

resource "google_project_iam_member" "admin-sa-role-token-creator" {
  project = var.project_id
  role    = "roles/iam.serviceAccountTokenCreator"
  member  = "serviceAccount:${google_service_account.admin-sa.email}"
}

resource "google_project_iam_member" "admin-sa-role-editor" {
  project = var.project_id
  role    = "roles/editor"
  member  = "serviceAccount:${google_service_account.admin-sa.email}"
}

resource "google_project_iam_member" "admin-sa-role-service-usage-admin" {
  project = var.project_id
  role    = "roles/serviceusage.serviceUsageAdmin"
  member  = "serviceAccount:${google_service_account.admin-sa.email}"
}

resource "google_project_iam_member" "admin-sa-role-project-iam-admin" {
  project = var.project_id
  role    = "roles/resourcemanager.projectIamAdmin"
  member  = "serviceAccount:${google_service_account.admin-sa.email}"
}

resource "google_service_account_iam_binding" "admin-sa-token-role-bind" {
  service_account_id = google_service_account.admin-sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  members = [
    "group:gcp-cashout-users@bjsscloud.net",
  ]
}

resource "google_storage_bucket_iam_binding" "tf-state-storage-admin" {
  bucket = google_storage_bucket.terraform_state.name

  role    = "roles/storage.admin"
  members = [
    "serviceAccount:${google_service_account.admin-sa.email}",
  ]
}