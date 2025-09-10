resource "google_storage_bucket" "terraform_state" {
  name           = "${var.application}-tf-state"
  location       = var.region
  force_destroy  = true  # Set to true if you want to delete the bucket even if it contains objects

  lifecycle {
    prevent_destroy = false  # Prevent accidental deletion of the bucket
  }
  
  versioning {
    enabled = true  # Enable versioning to keep historical versions of objects
  }

  uniform_bucket_level_access = true  # Enables uniform bucket-level access
}


# Outputs
output "bucket_name" {
  value = google_storage_bucket.terraform_state.name
}