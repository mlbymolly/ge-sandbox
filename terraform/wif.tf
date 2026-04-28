# ── Workload Identity Pool ────────────────────────────────────────────────────

resource "google_iam_workload_identity_pool" "gemini" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = "Gemini Enterprise WIF Pool"
  description               = "Allows external workloads to authenticate and call Gemini via Vertex AI"

  depends_on = [google_project_service.sts]
}

# ── GitHub Actions OIDC Provider ──────────────────────────────────────────────
# To use a different IdP (AWS, Azure AD, GitLab, etc.) replace the oidc block
# and attribute_mapping below. See:
#   https://cloud.google.com/iam/docs/workload-identity-federation

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.gemini.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  display_name                       = "GitHub Actions OIDC"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
    "attribute.ref"        = "assertion.ref"
    "attribute.actor"      = "assertion.actor"
  }

  # Only tokens from your org (and optionally a specific repo) are accepted.
  # Tighten this further with attribute.ref == 'refs/heads/main' for prod.
  attribute_condition = var.github_repo == "*" ? (
    "assertion.repository_owner == '${var.github_org}'"
    ) : (
    "assertion.repository == '${var.github_org}/${var.github_repo}'"
  )
}

# ── Service Account for Gemini / Vertex AI ────────────────────────────────────

resource "google_service_account" "gemini" {
  project      = var.project_id
  account_id   = var.service_account_id
  display_name = "Gemini Enterprise Runtime SA"
  description  = "Impersonated by WIF-authenticated workloads to call Vertex AI Gemini"
}

# Vertex AI User lets the SA call Gemini models (generateContent, etc.)
resource "google_project_iam_member" "aiplatform_user" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.gemini.email}"
}

# ── WIF → Service Account binding ────────────────────────────────────────────
# Allows tokens from the WIF pool to impersonate the SA.
# Uses principalSet (any token matching the attribute_condition above).

resource "google_service_account_iam_member" "wif_binding" {
  service_account_id = google_service_account.gemini.name
  role               = "roles/iam.workloadIdentityUser"

  member = var.github_repo == "*" ? (
    "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.gemini.name}/attribute.repository_owner/${var.github_org}"
    ) : (
    "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.gemini.name}/attribute.repository/${var.github_org}/${var.github_repo}"
  )
}
