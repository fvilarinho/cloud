resource "local_file" "gpt_environment" {
  filename = "../etc/${var.stack.gpt.name}/.env"
  content = <<EOT
EOT
}