# Prefect OSS on EC2 (SSM-first) - POC

This repo is a proof-of-concept for running Prefect OSS on a single EC2 instance
using Terraform, with SSM-first access (no SSH required). It is designed to be
boring, explicit, and reproducible: build the infrastructure with Terraform,
bootstrap Prefect on first boot, and operate it via SSM port forwarding.

The goal is to understand what it takes to run Prefect OSS in production-like
conditions, and to document the tradeoffs and rough edges before investing in
heavier infrastructure or managed services.

## How it works

- Terraform provisions a VPC, public subnets, security group, IAM role, and EC2.
- The EC2 instance is bootstrapped with user data:
  - installs Docker + Prefect
  - starts Prefect server and a Docker work pool worker via systemd
  - exposes port 4200 internally (no public ingress by default)
- Operators access the UI/API via SSM port forwarding to localhost.

## Repository layout

- `infra/`: Terraform root and modules
  - `modules/vpc`: VPC and subnet primitives
  - `modules/prefect_ec2`: EC2 + IAM + SG + user data
  - `templates/install_prefect.sh.tftpl`: Prefect bootstrap script
- `src/`: example flow + deployment config
- `sandbox/`: local Docker Compose setup with Nginx basic auth
- `ideas/`: reference notes/docs used in this POC

## Running the POC (high-level)

1) Apply infrastructure from `infra/`:

```
cd infra
terraform init
terraform apply
```

2) Start an SSM port-forward to access the UI/API:

```
aws ssm start-session \
  --target <instance-id> \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["4200"],"localPortNumber":["4200"]}'
```

3) Configure your Prefect client to use the forwarded API:

```
export PREFECT_API_URL=http://127.0.0.1:4200/api
```

4) Deployments (optional):

This POC stops at running flows on the server. Deployments require the server
to access your code (Git, image registry, or remote storage). Local file paths
from your laptop will not work on the EC2 worker.

If you want Git-based deployments, push this repo to GitHub and update
`src/prefect.yaml` with your repo URL. For private repos, add a Prefect Secret
block and reference it in the `pull` step, e.g.:

```
pull:
  - prefect.deployments.steps.git_clone:
      id: clone-repo
      repository: https://github.com/your-org/your-repo.git
      branch: main
      access_token: "{{ prefect.blocks.secret.github-access-token }}"
```

Then deploy:

```
prefect deploy --prefect-file src/prefect.yaml
```

## Nginx basic auth (.htpasswd)

The local `sandbox/` setup uses Nginx basic auth. The credential file is
`sandbox/nginx/.htpasswd`, which should not be committed. A placeholder
`sandbox/nginx/.htpasswd.example` is provided so you can copy it and generate
real credentials locally.

### Create your own `.htpasswd`

1) Copy the example file:

```
cp sandbox/nginx/.htpasswd.example sandbox/nginx/.htpasswd
```

2) Generate a bcrypt hash with `htpasswd` and replace the line in the file.

Install `htpasswd` (pick one):

- macOS (Homebrew):

```
brew install httpd
```

- Debian/Ubuntu:

```
sudo apt-get update
sudo apt-get install -y apache2-utils
```

- Alpine:

```
apk add --no-cache apache2-utils
```

Then generate a hash:

```
htpasswd -nbB <username> <password>
```

The output looks like:

```
<username>:$2y$05$...
```

Replace the single line in `sandbox/nginx/.htpasswd` with that output. You can
repeat the command for multiple users, adding one line per user.

### Alternative: generate with Docker (no local install)

```
docker run --rm httpd:2.4-alpine htpasswd -nbB <username> <password>
```

Copy the output into `sandbox/nginx/.htpasswd`.

### Notes

- Keep `sandbox/nginx/.htpasswd` out of version control; it contains password
  hashes.
- If you change the file while Nginx is running, restart the sandbox services
  so Nginx reloads the credentials.

## Why this is a production-like POC

This setup models a realistic baseline for production:
- SSM-first access and auditability
- infrastructure-as-code with safe defaults
- explicit security posture (no public UI by default)
- minimal moving parts (one EC2 instance, Docker worker)

It is intentionally small, so you can validate behavior and risk before
adding complexity (private subnets, RDS, ALB, CI/CD, etc.).

## Challenges and cons of Prefect OSS in production

Running Prefect OSS is viable, but there are tradeoffs:

- **No built-in auth**: OSS has no native login or API auth. If you expose the
  UI publicly, you must add an auth layer (ALB+Cognito, Nginx basic auth, etc.).
- **Network isolation required**: To keep it secure, you generally keep the
  UI/API private (SSM/VPN). This complicates CI/CD and external access.
- **Deployments need reachable code**: Docker work pools require the server to
  access your flow code (git clone, image registry, or remote storage). Local
  paths from your laptop will not work on the server.
- **CI/CD requires a reachable API**: With an SSM-only API, your deployments
  need to run from inside the VPC (e.g., a self-hosted GitHub runner). This POC
  does not include a CI/CD runner setup.
- **Operational ownership**: You own upgrades, backups, log shipping, and
  monitoring. There is no managed support layer.
- **Single-node limits**: This POC is one VM. Scaling to HA or multi-node
  execution requires additional architecture (RDS, ALB, private subnets, etc.).
- **Port-forward dependency**: SSM port-forward is great for security, but it is
  not ideal for unattended CI/CD unless you run a self-hosted runner in the VPC.

These are manageable, but they are real costs of OSS ownership.

## Prefect Cloud vs. OSS (practical note)

Prefect Cloud’s hobby plan is free, and the starter plan is around $100/month.
Both avoid most of this operational overhead while still letting you run flows
on your own infrastructure if you want. Unless you need to self-host for strict
requirements, treat this repo as a POC to learn the tradeoffs, not a
production-ready solution.

## Next steps (if you take this further)

- Add a Git-based deployment workflow (CI/CD inside the VPC)
- Move the Prefect DB to RDS
- Add an auth layer if public access is required
- Add backup/restore strategy for Prefect state
