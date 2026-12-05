resource "local_file" "nginx_settings" {
  filename = "../etc/nginx/conf.d/default.conf"
  content = <<EOT
server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

    server_name ${var.stack.cloud.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.cloud.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.cloud.name}.key;

	client_max_body_size 1G;

	location / {
		proxy_set_header Upgrade $http_upgrade;
		proxy_set_header Connection Upgrade;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_pass ${var.stack.cloud.listen_protocol}://${var.stack.cloud.hostname}:${var.stack.cloud.listen_port};
	}
}

server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

    server_name ${var.stack.code.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.code.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.code.name}.key;

	client_max_body_size 1G;

	location / {
        proxy_set_header Host $host;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection upgrade;
        proxy_set_header Accept-Encoding gzip;
		proxy_pass ${var.stack.code.listen_protocol}://${var.stack.code.hostname}:${var.stack.code.listen_port};
	}
}

server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

	server_name ${var.stack.git.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.git.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.git.name}.key;

	location / {
		proxy_set_header Upgrade $http_upgrade;
		proxy_set_header Connection Upgrade;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_pass ${var.stack.git.listen_protocol}://${var.stack.git.hostname}:${var.stack.git.listen_port};
	}
}

server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

	server_name ${var.stack.gpt.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.gpt.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.gpt.name}.key;

	location / {
		proxy_set_header Upgrade $http_upgrade;
		proxy_set_header Connection Upgrade;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_pass ${var.stack.gpt.listen_protocol}://${var.stack.gpt.hostname}:${var.stack.gpt.listen_port};
	}
}

server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

	server_name ${var.stack.notify.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.notify.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.notify.name}.key;

	location / {
		proxy_set_header Upgrade $http_upgrade;
		proxy_set_header Connection Upgrade;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_pass ${var.stack.notify.listen_protocol}://${var.stack.notify.hostname}:${var.stack.notify.listen_port};
	}
}

server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

	server_name ${var.stack.search.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.search.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.search.name}.key;

	location / {
        proxy_set_header Upgrade $http_upgrade;
		proxy_set_header Connection Upgrade;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_pass ${var.stack.search.listen_protocol}://${var.stack.search.hostname}:${var.stack.search.listen_port};
	}
}

server {
	listen ${var.host.listen_port};
	listen ${var.host.secure_listen_port} ssl;
	http2 on;

	server_name ${var.stack.stream.domain};

	ssl_certificate /etc/nginx/ssl/${var.stack.stream.name}.pem;
	ssl_certificate_key /etc/nginx/ssl/${var.stack.stream.name}.key;

	location / {
		proxy_set_header Upgrade $http_upgrade;
		proxy_set_header Connection Upgrade;
		proxy_set_header X-Real-IP $remote_addr;
		proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
		proxy_pass ${var.stack.stream.listen_protocol}://${var.stack.stream.hostname}:${var.stack.stream.listen_port};
	}
}
EOT
}