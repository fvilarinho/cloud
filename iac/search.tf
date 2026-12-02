resource "random_password" "search_token" {
  length  = 64
  special = false
}

resource "local_file" "search_limiter" {
  filename = "../${var.stack.search.base_dir}/etc/limiter.toml"
  content  = <<EOT
[botdetection]
ipv4_prefix = 32
ipv6_prefix = 48

trusted_proxies = [
  "127.0.0.0/8",
  "::1",
  "10.0.0.0/8",
  "172.16.0.0/12",
  "192.168.0.0/16",
  "fd00::/8"
]

[botdetection.ip_lists]
pass_ip = [
  "0.0.0.0/0",   # All IPv4 addresses
  "::/0"         # All IPv6 addresses
]

[botdetection.ip_limit]
filter_link_local = false
link_token = false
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