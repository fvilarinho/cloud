resource "random_password" "search_token" {
  length  = 64
  special = false
}

resource "local_file" "search_limiter" {
  filename = "../${var.stack.search.base_dir}/etc/limiter.toml"
  content  = <<EOT
[botdetection.ip_lists]
pass_ip = [
  "127.0.0.1",
  "192.168.0.0/16",
  "10.0.0.0/8",
  "172.16.0.0/12"
]

[botdetection.ip_limit]
filter_link_local = false
EOT
}

resource "local_file" "search_settings" {
  filename = "../${var.stack.search.base_dir}/etc/settings.yml"
  content  = <<EOT
use_default_settings: true

server:
  secret_key: "${random_password.search_token.result}"
  bind_address: "0.0.0.0"
  port: ${var.stack.search.listen_port}
  limiter: false
  public_instance: false

search:
  safe_search: 0
  formats:
    - html
    - json
EOT

  depends_on = [ random_password.search_token ]
}