# Local Sandbox: Prefect + Postgres + Nginx (Basic Auth)

This sandbox runs three services via Docker Compose:
- Prefect server (API/UI)
- Postgres (for Prefect persistence)
- Nginx (reverse proxy with basic auth)

## How Nginx security works

Nginx protects the Prefect UI/API with HTTP Basic Auth. Any request to
`http://localhost:8080` must include valid credentials. The credentials are
stored in `sandbox/nginx/.htpasswd` and mounted into the container.

- Default creds: `admin` / `admin`
- To change: regenerate `sandbox/nginx/.htpasswd` (e.g. `htpasswd` or `openssl`)

In `sandbox/nginx/nginx.conf`, these lines enforce auth:

```
auth_basic "Restricted";
auth_basic_user_file /etc/nginx/.htpasswd;
```

## Running the stack

From the repo root:

```
cd sandbox
docker compose up
```

Open `http://localhost:8080` and enter the basic auth credentials.

## Configure Prefect client to use this server

When Nginx is in front, the Prefect API is accessible at:

```
http://localhost:8080/api
```

Set it in your local shell before running flows (include basic-auth creds):

```
export PREFECT_API_URL=http://admin:admin@localhost:8080/api
```

Then run your flow as usual (example):

```
python src/basic_flow.py
```

## Notes

- The Prefect server itself listens on port 4200 inside Docker, but you should
  use port 8080 via Nginx so auth applies.
- If you want to bypass auth for local testing, comment out the `auth_basic`
  lines in `sandbox/nginx/nginx.conf` and restart the stack.
- If you see a confusing 401 page after restarting Nginx, your browser may have
  cached basic-auth creds. Try an incognito/private window to force a prompt.
- With Nginx + basic auth, set the API URL with credentials so CLI calls work:
  `export PREFECT_API_URL=http://admin:admin@localhost:8080/api`.
- To bypass Nginx (no auth), point directly at the Prefect container:
  `export PREFECT_API_URL=http://localhost:4200/api`.
- If you see `EventsWorker` warnings, it is often from WebSocket auth/proxying.
  Options: use the Nginx config in this sandbox (it forwards upgrades), bypass
  Nginx for CLI as above, or disable auth locally while testing.
