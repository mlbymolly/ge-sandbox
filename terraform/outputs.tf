output "workload_identity_pool_name" {
  description = "Full resource name of the WIF pool (use in GitHub Actions OIDC config)"
  value       = google_iam_workload_identity_pool.gemini.name
}

output "workload_identity_provider_name" {
  description = "Full provider resource name — set as WORKLOAD_IDENTITY_PROVIDER in GH Actions"
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "service_account_email" {
  description = "SA email — set as SERVICE_ACCOUNT in GH Actions"
  value       = google_service_account.gemini.email
}

# Drop this block into a GitHub Actions workflow step to authenticate:
output "github_actions_usage_hint" {
  description = "Copy-paste snippet for google-github-actions/auth"
  value       = <<-EOT
    - uses: google-github-actions/auth@v2
      with:
        workload_identity_provider: '${google_iam_workload_identity_pool_provider.github.name}'
        service_account: '${google_service_account.gemini.email}'
  EOT
}
