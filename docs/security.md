# Security posture and limitations

## Controls implemented

- Published service ports bind to localhost; the API, Prometheus, Loki, Grafana and Alloy endpoints are not designed for untrusted users and do not provide a complete authentication boundary.
- PostgreSQL is isolated on an internal Compose network and has no published host port.
- The API image runs as a non-root user, drops all Linux capabilities and enables `no-new-privileges`.
- Nginx suppresses its version token, limits request body size and adds baseline anti-sniffing, frame and referrer headers.
- Grafana sign-up is disabled.
- Secrets are supplied through an ignored local `.env` file, not committed to Git.
- Terraform state, local environments, backups, and Python cache files are ignored.
- Docker JSON logs are rotated at 10 MB per file with three files retained per service.
- Alloy's Docker socket access is documented as highly privileged.

## Remaining risks

- Docker socket access effectively grants broad control over the Docker daemon.
- Local `.env` secrets are plaintext on disk.
- Local SQL backups are unencrypted and have no off-host copy or retention policy.
- Persistent Docker volumes are local and unencrypted; volume persistence is not a substitute for independent backups.
- Container images are pinned to tags, not immutable digests.
- The stack is not designed for internet exposure or multi-user production use.

## Operational guidance

Use unique local passwords, restrict access to the workstation, keep Docker Desktop and images updated, and never publish the stack directly to the internet. Review dependency and image scan findings before changing versions.
