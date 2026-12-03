resource "local_file" "gpt_environment" {
  filename = "../gpt/.env"
  content = <<EOT
EOT
}