# My Own Cloud

A self-hosted personal cloud stack. Terraform generates all configuration and
TLS certificates, then deploys a Docker Compose stack of self-hosted services
behind an nginx reverse proxy. TLS certificates are issued automatically via
Let's Encrypt using a Cloudflare DNS-01 challenge.

## Architecture

Deployment is a two-phase flow:

1. **`deploy.sh`** runs Terraform (in `iac/`) to:
   - Register an ACME account and issue Let's Encrypt certificates for the
     cloud, Code Server, Git, GPT, notification, search, and streaming domains
     (`iac/certificate.tf`).
   - Render the `docker-compose.yml`, nginx config, and per-service config
     files under `etc/` from the `stack` variable (`iac/stack.tf`,
     `iac/nginx.tf`, etc.).
   - Generate credentials for the Gitea runner, SearXNG, and camera MCP server
     in the generated Compose and per-service config files.
   - Copy all generated files and TLS certificates to the target host over SSH,
     along with `start.sh` / `stop.sh`.
2. **`start.sh` / `stop.sh`** run on the host to bring the Docker Compose stack
   up or down.

All external traffic terminates at nginx, which reverse-proxies each domain to
the appropriate backend container over HTTP.

## Services

| Service | Image / role | Description |
|---|---|---|
| etcd | [Settings server](https://etcd.io/) | Supplies runtime settings to the nginx proxy |
| nginx | [Reverse proxy](https://nginx.org/) | Terminates TLS and routes requests to the service containers |
| server | [Storage server](https://owncloud.com/) | Storage server (downloads, files, movies, photos, music) |
| code | [Code server](https://code.visualstudio.com/docs/remote/vscode-server) | Browser-based VS Code environment with persistent configuration |
| git | [Git server](https://about.gitea.com/) | Self-hosted Git server |
| git-runner | [Git actions runner](https://docs.gitea.com/usage/actions/act-runner) | CI runner registered against the Gitea instance |
| gpt | [AI platform](https://anythingllm.com/) | LLM chat UI configured to use its built-in LLM |
| mcp-servers-cameras | [Camera MCP Server](https://github.com/fvilarinho/mcp-servers) | MCP server exposing a camera (motion based) endpoint |
| notify | [Notification server](https://ntfy.sh/) | Push notification server |
| search | [Search engine](https://docs.searxng.org/) | Privacy-respecting metasearch engine |
| stream | [Streaming server](https://jellyfin.org/) | Media server for streaming movies, music, and photos/videos |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) (on the machine running `deploy.sh`)
- [Docker](https://docs.docker.com/get-docker/) with Compose (on the target host)
- A [Cloudflare](https://www.cloudflare.com/) account with an API token that can
  manage DNS for your domains
- SSH access to the target host with a private key
- DNS records for each service domain pointing at the host

## Configuration

Terraform variables are defined in `iac/variables.tf`. Provide values via a
`terraform.tfvars` file (git-ignored) or `-var` flags. The main inputs are:

- **`cloudflare`** — API token used for DNS-01 challenges (sensitive).
- **`host`** — target host attributes: `home_dir`, `name`, `user`,
  `private_key_filename`, `listen_port`, `secure_listen_port`.
- **`stack`** — per-service configuration (domain, image, container name,
  hostname, listen port/protocol, base directory, and service-specific settings).
  This includes the `code` service, which is exposed through nginx and stores
  its configuration in a Docker volume.

Terraform generates the Gitea runner registration token in `docker-compose.yml`
and the SearXNG secret key and camera MCP API token in their per-service config
files. These generated files are git-ignored. Terraform state also contains
generated credential values and should be protected accordingly.

## Usage

Deploy (generate config + certificates, then push to the host):

```bash
./deploy.sh
```

Start the stack (run on the host):

```bash
./start.sh
```

Stop the stack (run on the host):

```bash
./stop.sh
```

`start.sh` / `stop.sh` check that Docker is installed and run
`docker compose up -d` / `docker compose down`. They also source `.secrets` if
that file exists; the current Terraform configuration does not generate it.

## Repository layout

```
.
├── deploy.sh                 # Runs Terraform to generate config + deploy to host
├── start.sh                  # docker compose up -d (on host)
├── stop.sh                   # docker compose down (on host)
├── docker-compose.yml        # Generated Docker Compose stack (git-ignored)
├── etc/                      # Generated service configs and TLS certificates (git-ignored)
└── iac/                      # Terraform configuration
    ├── certificate.tf         # ACME / Let's Encrypt certificates
    ├── etcd.tf                # Generated runtime settings for etcd
    ├── gpt.tf                 # Generated GPT service environment file
    ├── main.tf                # Provider configuration and required provider versions
    ├── mcp-servers-cameras.tf # Camera MCP configuration and API token
    ├── nginx.tf               # Generated nginx settings and virtual hosts
    ├── search.tf              # Generated SearXNG configuration and secret key
    ├── stack.tf               # Compose generation and host file provisioning
    └── variables.tf           # Input variable definitions
```

Terraform generates `docker-compose.yml` and the `etc/` tree, including nginx
configuration, TLS certificates, and per-service settings. These artifacts and
Terraform state (`iac/terraform.tfstate*`) are git-ignored. Terraform state
contains generated credential values and should be protected accordingly.

## License

Licensed under the [Apache License 2.0](LICENSE).
