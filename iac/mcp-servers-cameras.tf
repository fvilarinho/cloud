resource "random_password" "mcp-servers-cameras-api_token" {
  length  = 64
  special = false
}

resource "local_file" "mcp-servers-cameras-settings" {
  filename = "../etc/${var.stack.mcp-servers-cameras.base_dir}/config.ini"
  content  = <<EOT
[server]
bearer_token = ${random_password.mcp-servers-cameras-api_token.result}

[office]
bearer_token = ${random_password.mcp-servers-cameras-api_token.result}
url = ${var.stack.mcp-servers-cameras.api_base_url}/office
timeout = ${var.stack.mcp-servers-cameras.api_timeout}

[bedroom]
bearer_token = ${random_password.mcp-servers-cameras-api_token.result}
url = ${var.stack.mcp-servers-cameras.api_base_url}/bedroom
timeout = ${var.stack.mcp-servers-cameras.api_timeout}
EOT

  depends_on = [ random_password.mcp-servers-cameras-api_token ]
}