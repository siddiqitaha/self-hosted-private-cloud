# Self-Hosted Private Cloud

A secure, **SSO-protected** multi-service stack that runs on a single Linux host — the capabilities of
several SaaS tools without the recurring cost or handing your data to third parties.

> A clean, generalized version of a 13-service private cloud I built and operate. This repo ships the
> security backbone (reverse proxy + SSO + identity) and a sample protected app; you drop your own
> services in behind it.

## Architecture

```
                    Internet
                       │  :443 (auto-TLS)
                 ┌─────▼─────┐
                 │   Caddy   │  reverse proxy
                 └──┬─────┬──┘
        forward_auth│     │ reverse_proxy
                 ┌──▼──┐  └────────────► your apps (whoami sample)
                 │Authelia│  SSO + 2FA
                 └──┬──┘
                LDAP│
                 ┌──▼──┐
                 │LLDAP│  user & group directory
                 └─────┘
```

Every request to a protected host is checked by Authelia (`forward_auth`); unauthenticated users are
bounced to the SSO portal and back. Users and groups live in LLDAP.

## What's included

- **Caddy** — reverse proxy with automatic HTTPS.
- **Authelia** — single sign-on, two-factor, brute-force regulation, access-control rules.
- **LLDAP** — lightweight identity provider (users/groups) with a web admin UI.
- **whoami** — a sample protected app (replace with your ERP, files, wiki, dashboards…).
- **`scripts/backup.sh`** — tars every named volume, with optional Telegram success/failure alerts.

## Quick start

```bash
cp .env.example .env                 # set DOMAIN + generate secrets (openssl rand -hex 32)
# replace example.com in caddy/Caddyfile and authelia/configuration.yml with your domain
docker compose up -d
```

Point `*.yourdomain` (auth / app / users) at the host and Caddy handles TLS.

| Command | Does |
| --- | --- |
| `make up` / `make down` | start / stop |
| `make logs` | tail logs |
| `make config` | validate the compose file |
| `make backup` | back up all volumes |

## Security model

- Default-deny access control; per-host policies (`one_factor`, `two_factor`).
- Secrets injected via environment, never committed (`.env` is git-ignored).
- Brute-force regulation + 2FA on sensitive hosts.
- All inter-service traffic stays on an internal Docker network; only Caddy is exposed.

> Production notes: run behind a firewall (UFW) with Fail2ban, keep `.env` `chmod 600`, and store
> backups off-host.
