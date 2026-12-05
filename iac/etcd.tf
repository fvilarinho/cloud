resource "local_file" "etcd_settings" {
  filename = "../etc/etcd/settings.json"
  content = <<EOT
{
	"port": {
		"description": "Network port to listen the requests.",
		"value": ${var.host.listen_port}
	},
	"securePort": {
		"description": "Network port to listen the secure requests.",
		"value": ${var.host.secure_listen_port}
	}
}
EOT
}
