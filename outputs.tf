output "atlantis_url" {
  description = "URL of the Atlantis server"
  value       = module.atlantis.url
}

output "webhook_url" {
  description = "Webhook URL to register on GitHub (append to repo/org settings)"
  value       = "${module.atlantis.url}/events"
}

output "webhook_secret_arn" {
  description = "Secrets Manager ARN for the GitHub webhook secret"
  value       = module.secrets_manager["github-webhook-secret"].secret_arn
}

output "sqs_test_queue_url" {
  description = "URL of the SQS test queue"
  value       = module.sqs_test_queue.queue_url
}

output "sqs_test_queue_arn" {
  description = "ARN of the SQS test queue"
  value       = module.sqs_test_queue.queue_arn
}
