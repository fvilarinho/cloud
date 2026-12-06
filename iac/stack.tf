resource "local_file" "stack" {
  filename = "../docker-compose.yml"
  content  = <<EOT
services:
  # ${var.stack.cloud.description}
  ${var.stack.cloud.name}:
    image: ${var.stack.cloud.package}
    container_name: ${var.stack.cloud.name}
    hostname: ${var.stack.cloud.hostname}
    restart: always
    environment:
      - OWNCLOUD_DOMAIN=${var.stack.cloud.domain}
      - OWNCLOUD_TRUSTED_DOMAINS=localhost,${var.stack.cloud.hostname},${var.stack.cloud.domain}
    volumes:
      - ${var.stack.cloud.name}_data:/mnt/data
      - /mnt/data/downloads:/media/downloads
      - /mnt/data/files:/media/files
      - /mnt/data/movies:/media/movies
      - /mnt/data/photos_videos:/media/photos_videos
      - /mnt/data/music:/media/music

  # ${var.stack.code.description}
  ${var.stack.code.name}:
    image: ${var.stack.code.package}
    container_name: ${var.stack.code.name}
    hostname: ${var.stack.code.hostname}
    extra_hosts:
      - "host.docker.internal:host-gateway"
    restart: always
    volumes:
      - ${var.stack.code.name}_data:/root/.local/share/code-server
      - /var/run/docker.sock:/var/run/docker.sock
      - ./etc/code/id_rsa:/root/.ssh/id_rsa
      - ./etc/code//id_rsa.pub:/root/.ssh/id_rsa.pub
      - /mnt/workspace/projects:/workspace/projects

  # ${var.stack.git.description}
  ${var.stack.git.name}:
    image: ${var.stack.git.package}
    container_name: ${var.stack.git.name}
    hostname: ${var.stack.git.hostname}
    restart: always
    volumes:
      - ${var.stack.git.name}_data:/data

  # ${var.stack.git-runner.description}
  ${var.stack.git-runner.name}:
    image: ${var.stack.git-runner.package}
    container_name: ${var.stack.git-runner.name}
    hostname: ${var.stack.git-runner.hostname}
    environment:
      - GITEA_INSTANCE_URL=${var.stack.git.listen_protocol}://${var.stack.git.hostname}:${var.stack.git.listen_port}
      - GITEA_RUNNER_NAME=${var.stack.git-runner.name}
      - GITEA_RUNNER_LABELS=${var.stack.git-runner.labels}
      - GITEA_RUNNER_REGISTRATION_TOKEN=${var.stack.git.runner_token}
    restart: always
    volumes:
      - ${var.stack.git-runner.name}_data:/data
      - /var/run/docker.sock:/var/run/docker.sock
    depends_on:
      - ${var.stack.git.name}

  # ${var.stack.gpt.description}
  ${var.stack.gpt.name}:
    image: ${var.stack.gpt.package}
    container_name: ${var.stack.gpt.name}
    hostname: ${var.stack.gpt.hostname}
    extra_hosts:
      - "host.docker.internal:host-gateway"
    restart: always
    environment:
      - STORAGE_DIR=/app/server/storage
    cap_add:
      - SYS_ADMIN
    volumes:
      - ${var.stack.gpt.name}_data:/app/server/storage
      - ./etc/${var.stack.gpt.name}/.env:/app/server/.env

  # ${var.stack.mcp-servers-cameras.description}
  ${var.stack.mcp-servers-cameras.name}:
    image: ${var.stack.mcp-servers-cameras.package}
    container_name: ${var.stack.mcp-servers-cameras.name}
    hostname: ${var.stack.mcp-servers-cameras.hostname}
    restart: always
    volumes:
      - ./etc/${var.stack.mcp-servers-cameras.base_dir}/config.ini:/home/server/etc/config.ini:ro

  # ${var.stack.notify.description}
  ${var.stack.notify.name}:
    image: ${var.stack.notify.package}
    container_name: ${var.stack.notify.name}
    hostname: ${var.stack.notify.hostname}
    restart: always
    command: serve
    environment:
      - NTFY_BASE_URL=https://${var.stack.notify.domain}
      - NTFY_ENABLE_LOGIN=true
      - NTFY_REQUIRE_LOGIN=true
      - NTFY_BEHIND_PROXY=true
      - NTFY_AUTH_FILE=/var/lib/ntfy/auth.db
      - NTFY_AUTH_DEFAULT_ACCESS=deny-all
      - NTFY_UPSTREAM_BASE_URL=https://ntfy.sh
    volumes:
      - ${var.stack.notify.name}_data:/var/lib/ntfy

  # ${var.stack.search.description}
  ${var.stack.search.name}:
    image: ${var.stack.search.package}
    container_name: ${var.stack.search.name}
    hostname: ${var.stack.search.hostname}
    restart: always
    environment:
      - SEARXNG_BASE_URL=https://${var.stack.search.domain}
    volumes:
      - ./etc/${var.stack.search.base_dir}/limiter.toml:/etc/searxng/limiter.toml:ro
      - ./etc/${var.stack.search.base_dir}/settings.yml:/etc/searxng/settings.yml:ro
    cap_drop:
      - ALL
    cap_add:
      - CHOWN
      - SETGID
      - SETUID

  # ${var.stack.stream.description}
  ${var.stack.stream.name}:
    image: ${var.stack.stream.package}
    container_name: ${var.stack.stream.name}
    hostname: ${var.stack.stream.hostname}
    ports:
      - 8096:8096/tcp
      - 7359:7359/udp
    restart: always
    environment:
      - JELLYFIN_PublishedServerUrl=https://${var.stack.stream.domain}
    volumes:
      - ${var.stack.stream.name}-config_data:/config
      - ${var.stack.stream.name}-cache_data:/cache
      - /mnt/data/movies:/movies
      - /mnt/data/music:/music

  # Settings server.
  etcd:
    image: ghcr.io/fvilarinho/etcd:1.2.0
    container_name: etcd
    hostname: etcd
    restart: always
    volumes:
      - etcd_data:/home/user/data
      - ./etc/etcd/settings.json:/home/user/etc/nginx.json:ro

  # Proxy server.
  nginx:
    image: ghcr.io/fvilarinho/nginx:1.2.0
    container_name: nginx
    hostname: nginx
    extra_hosts:
      - "host.docker.internal:host-gateway"
    restart: always
    ports:
      - "${var.host.listen_port}:${var.host.listen_port}"
      - "${var.host.secure_listen_port}:${var.host.secure_listen_port}"
    volumes:
      - ./etc/nginx/conf.d/default.conf:/home/user/etc/nginx/conf.d/default.conf:ro
      - ./etc/nginx/ssl:/etc/nginx/ssl:ro
    depends_on:
      - etcd
      - ${var.stack.cloud.name}
      - ${var.stack.code.name}
      - ${var.stack.git.name}
      - ${var.stack.git-runner.name}
      - ${var.stack.gpt.name}
      - ${var.stack.mcp-servers-cameras.name}
      - ${var.stack.notify.name}
      - ${var.stack.search.name}
      - ${var.stack.stream.name}

volumes:
  etcd_data:
  ${var.stack.cloud.name}_data:
  ${var.stack.code.name}_data:
  ${var.stack.git.name}_data:
  ${var.stack.git-runner.name}_data:
  ${var.stack.gpt.name}_data:
  ${var.stack.notify.name}_data:
  ${var.stack.stream.name}-config_data:
  ${var.stack.stream.name}-cache_data:
EOT
}

data "local_file" "stack_private_key" {
  filename = abspath(pathexpand(var.host.private_key_filename))
}

resource "null_resource" "stack_environment" {
  triggers = {
    hash = "${local_sensitive_file.cloud_certificate.content_md5}|${local_sensitive_file.code_certificate.content_md5}|${local_sensitive_file.code_private_key.content_md5}|${local_sensitive_file.git_certificate.content_md5}|${local_sensitive_file.gpt_certificate.content_md5}|${local_file.mcp-servers-cameras-settings.content_md5}|${local_file.nginx_settings.content_md5}|${local_file.nginx_settings.content_md5}|${local_sensitive_file.notify_certificate.content_md5}|${local_sensitive_file.search_certificate.content_md5}|${local_file.search_limiter.content_md5}|${local_file.search_settings.content_md5}|${local_file.stack.content_md5}|${local_sensitive_file.stream_certificate.content_md5}|${filemd5(abspath("../start.sh"))}|${filemd5(abspath("../stop.sh"))}"
  }

  connection {
    host        = var.host.name
    user        = var.host.user
    private_key = data.local_file.stack_private_key.content
  }

  provisioner "remote-exec" {
    inline = [
      "mkdir -p ${var.host.home_dir}/etc/etcd",
      "mkdir -p ${var.host.home_dir}/etc/nginx/conf.d",
      "mkdir -p ${var.host.home_dir}/etc/nginx/ssl",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.cloud.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.code.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.git.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.git-runner.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.gpt.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.mcp-servers-cameras.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.notify.base_dir}",
      "mkdir -p ${var.host.home_dir}/etc/${var.stack.search.base_dir}",
    ]
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.code_private_key.filename))
    destination = "${var.host.home_dir}/etc/code/${basename(abspath(pathexpand(local_sensitive_file.code_private_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.code_public_key.filename))
    destination = "${var.host.home_dir}/etc/code/${basename(abspath(pathexpand(local_sensitive_file.code_public_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.etcd_settings.filename))
    destination = "${var.host.home_dir}/etc/etcd/${basename(abspath(pathexpand(local_file.etcd_settings.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.nginx_settings.filename))
    destination = "${var.host.home_dir}/etc/nginx/conf.d/${basename(abspath(pathexpand(local_file.nginx_settings.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.cloud_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.cloud_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.cloud_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.cloud_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.code_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.code_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.code_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.code_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.git_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.git_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.git_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.git_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.gpt_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.gpt_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.gpt_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.gpt_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.notify_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.notify_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.notify_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.notify_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.search_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.search_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.search_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.search_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.stream_certificate.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.stream_certificate.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_sensitive_file.stream_certificate_key.filename))
    destination = "${var.host.home_dir}/etc/nginx/ssl/${basename(abspath(pathexpand(local_sensitive_file.stream_certificate_key.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.gpt_environment.filename))
    destination = "${var.host.home_dir}/etc/${var.stack.gpt.name}/${basename(abspath(pathexpand(local_file.gpt_environment.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.mcp-servers-cameras-settings.filename))
    destination = "${var.host.home_dir}/etc/${var.stack.mcp-servers-cameras.base_dir}/${basename(abspath(pathexpand(local_file.mcp-servers-cameras-settings.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.search_limiter.filename))
    destination = "${var.host.home_dir}/etc/${var.stack.search.base_dir}/${basename(abspath(pathexpand(local_file.search_limiter.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.search_settings.filename))
    destination = "${var.host.home_dir}/etc/${var.stack.search.base_dir}/${basename(abspath(pathexpand(local_file.search_settings.filename)))}"
  }

  provisioner "file" {
    source      = abspath(pathexpand(local_file.stack.filename))
    destination = "${var.host.home_dir}/${basename(abspath(pathexpand(local_file.stack.filename)))}"
  }

  provisioner "file" {
    source      = "../start.sh"
    destination = "${var.host.home_dir}/start.sh"
  }

  provisioner "file" {
    source      = "../stop.sh"
    destination = "${var.host.home_dir}/stop.sh"
  }

  depends_on = [
    local_sensitive_file.cloud_certificate,
    local_sensitive_file.cloud_certificate_key,
    local_sensitive_file.code_certificate,
    local_sensitive_file.code_certificate_key,
    local_sensitive_file.code_private_key,
    local_sensitive_file.code_public_key,
    local_file.etcd_settings,
    local_sensitive_file.git_certificate,
    local_sensitive_file.git_certificate_key,
    local_sensitive_file.gpt_certificate,
    local_sensitive_file.gpt_certificate_key,
    local_file.mcp-servers-cameras-settings,
    local_sensitive_file.notify_certificate,
    local_sensitive_file.notify_certificate_key,
    local_file.nginx_settings,
    local_file.search_limiter,
    local_file.search_settings,
    local_sensitive_file.search_certificate,
    local_sensitive_file.search_certificate_key,
    local_sensitive_file.stream_certificate,
    local_sensitive_file.stream_certificate_key
  ]
}