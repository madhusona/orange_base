# OrangeBase

OrangeBase is a modular, multi-tenant application platform built with **Elixir**, **Phoenix**, and **PostgreSQL**. It provides a reusable foundation for institution-level applications with tenant-isolated data, API authentication, module enablement, permissions, background processing, and production deployment.

> This README is an editable starting point. Replace the repository URL, maintainers, licence, screenshots, module details, and API examples as the project evolves.

## Features

- PostgreSQL schema-based multi-tenancy
- JWT authentication
- Tenant-aware request processing
- Role and permission checks
- Per-tenant module enablement
- REST APIs with OpenAPI documentation
- Background jobs with Oban
- Soft deletion and restoration
- File and attachment support
- Production releases using systemd and Nginx
- Optional cloud and local AI integrations

## Technology Stack

| Layer | Technology |
|---|---|
| Language | Elixir 1.17.3 |
| Runtime | Erlang/OTP 27 |
| Framework | Phoenix 1.8 |
| Database | PostgreSQL |
| ORM | Ecto |
| Background jobs | Oban |
| HTTP server | Bandit |
| Authentication | JWT |
| API documentation | OpenAPI / Swagger |
| Reverse proxy | Nginx |
| Production service | systemd |
| Client applications | Flutter, web, or external API clients |

## Architecture

OrangeBase uses a modular, multi-tenant architecture.

### Tenant isolation

Each tenant can use an independent PostgreSQL schema:

```text
public
school_1
school_2
organisation_1
```

Typical request flow:

```text
Incoming request
      ↓
Authentication
      ↓
Tenant resolution
      ↓
Tenant context
      ↓
Module and permission validation
      ↓
Tenant-scoped database operation
```

### Module enablement

Modules can be independently enabled for each tenant.

Example:

```text
Tenant: school_1

Enabled modules:
- Notices
- Vehicle Tracker
- Language Coach
```

## Modules

Update this list as modules are added or renamed.

### Core Platform

- Authentication
- Tenant management
- User and role management
- Module enablement
- Permission validation
- Attachments
- Operational and audit support

### Notices

- Create, list, view, update, and delete notices
- Soft delete and restore
- Tenant-isolated data
- Permission-controlled endpoints

### Vehicle Tracker

- Vehicle and driver management
- Route and trip management
- Public tracking endpoints
- Trip and location status
- Tenant-specific fleet data
- OpenAPI documentation

### Language Coach

- Voice-based spoken-English practice
- Speech-to-text processing
- Grammar and vocabulary feedback
- Corrected simple sentences
- Encouragement and next-question generation
- Session and turn tracking
- Cloud or local AI provider configuration
- Audio-retention controls

## Project Structure

```text
orange_base/
├── assets/
├── config/
│   ├── config.exs
│   ├── dev.exs
│   ├── prod.exs
│   ├── runtime.exs
│   └── test.exs
├── lib/
│   ├── orange_base/
│   │   ├── accounts/
│   │   ├── attachments/
│   │   ├── notices/
│   │   ├── tenancy/
│   │   ├── vehicle_tracker/
│   │   └── language_coach/
│   ├── orange_base_web/
│   │   ├── controllers/
│   │   ├── plugs/
│   │   ├── router.ex
│   │   └── endpoint.ex
│   └── orange_base.ex
├── priv/
│   ├── repo/
│   │   └── migrations/
│   └── static/
├── rel/
├── test/
├── mix.exs
├── mix.lock
└── README.md
```

## Requirements

- Erlang/OTP 27
- Elixir 1.17.3
- Phoenix 1.8
- PostgreSQL
- Git
- Node.js and npm only when required by the assets setup

Check installed versions:

```bash
erl -noshell -eval '
io:format("OTP: ~s~nERTS: ~s~n", [
  erlang:system_info(otp_release),
  erlang:system_info(version)
]),
halt().
'

elixir --version
mix --version
psql --version
```

`mix phx.new --version` displays the Phoenix installer version. The Phoenix version used by the project is defined in `mix.exs` and `mix.lock`.

## Local Development

### 1. Clone the repository

```bash
git clone YOUR_REPOSITORY_URL
cd orange_base
```

### 2. Install Hex, Rebar, and dependencies

```bash
mix local.hex --force
mix local.rebar --force
mix deps.get
```

### 3. Configure the environment

Create `.env`:

```env
MIX_ENV=dev
PHX_HOST=localhost
PORT=4000
DATABASE_URL=ecto://postgres:postgres@127.0.0.1/orange_base_dev
SECRET_KEY_BASE=replace_with_generated_secret
JWT_SECRET=replace_with_generated_secret
```

Generate a secret:

```bash
mix phx.gen.secret
```

Load the environment:

```bash
set -a
source .env
set +a
```

Never commit `.env`:

```bash
grep -qxF '.env' .gitignore || echo '.env' >> .gitignore
```

### 4. Create and migrate the database

```bash
mix ecto.create
mix ecto.migrate
```

Run tenant migrations when required:

```bash
mix run -e 'OrangeBase.Tenancy.migrate_all()'
```

### 5. Install frontend dependencies

Only when `assets/package.json` exists:

```bash
if [ -f assets/package.json ]; then
  (
    cd assets
    npm install
  )
fi
```

### 6. Start Phoenix

```bash
mix phx.server
```

Open:

```text
http://localhost:4000
```

## Environment Variables

| Variable | Required | Description |
|---|---:|---|
| `MIX_ENV` | Yes | Runtime environment |
| `PHX_HOST` | Yes | Public application hostname |
| `PORT` | Yes | Internal Phoenix HTTP port |
| `DATABASE_URL` | Yes | PostgreSQL connection URL |
| `SECRET_KEY_BASE` | Yes | Phoenix signing and encryption secret |
| `JWT_SECRET` | Yes | JWT signing secret |
| `RELEASE_COOKIE` | Production | Erlang release cookie |
| `POOL_SIZE` | Production | Database connection pool size |
| `ECTO_IPV6` | Optional | Enables IPv6 database socket options |
| `DNS_CLUSTER_QUERY` | Optional | DNS-based release clustering |

Find all project-specific environment variables:

```bash
grep -RhoE   'System\.(get_env|fetch_env!)\("[A-Z0-9_]+"\)'   config lib |
sort -u
```

Never commit database passwords, private keys, API keys, JWT secrets, or production environment files.

## Database Migrations

### Development

```bash
mix ecto.migrate
```

### Tenant migrations

```bash
mix run -e 'OrangeBase.Tenancy.migrate_all()'
```

### Production release migrations

```bash
_build/prod/rel/orange_base/bin/orange_base   eval 'OrangeBase.Release.migrate()'
```

```bash
_build/prod/rel/orange_base/bin/orange_base   eval 'OrangeBase.Release.migrate_tenants()'
```

Use the migration functions implemented in the current codebase. Before deployment, back up the database and check for duplicate migration timestamps or duplicate module names.

## Authentication

Typical flow:

```text
POST /api/login
      ↓
JWT token
      ↓
Authorization: Bearer <token>
      ↓
Tenant and permission validation
      ↓
Protected API response
```

Example login request:

```bash
curl -X POST http://localhost:4000/api/login   -H "Content-Type: application/json"   -d '{
    "email": "admin@example.com",
    "password": "change_me"
  }'
```

Example authenticated request:

```bash
curl http://localhost:4000/api/me   -H "Authorization: Bearer YOUR_TOKEN"
```

Update the request fields and paths to match the actual API.

## API Documentation

When enabled, OpenAPI or Swagger documentation may be available at a route such as:

```text
/api/openapi
/api/swagger
/swagger
/docs
```

Suggested API groups:

- Authentication
- Tenants
- Modules
- Users
- Notices
- Vehicle Tracker
- Language Coach
- Attachments
- Administration

Replace the routes above with the actual OrangeBase documentation URL.

## Testing

Run all tests:

```bash
mix test
```

Run a specific test:

```bash
mix test test/path/to/test_file.exs
```

Run a test at a specific line:

```bash
mix test test/path/to/test_file.exs:25
```

Check formatting:

```bash
mix format --check-formatted
```

Optional checks when configured:

```bash
mix credo
mix hex.outdated
```

## Production Build

Load production variables:

```bash
set -a
source .env
set +a
```

Download and compile dependencies:

```bash
mix deps.get --only prod
MIX_ENV=prod mix deps.compile
MIX_ENV=prod mix compile
```

Install asset dependencies when required:

```bash
if [ -f assets/package.json ]; then
  (
    cd assets
    npm ci
  )
fi
```

Compile assets:

```bash
MIX_ENV=prod mix assets.deploy
```

Generate release helpers when absent:

```bash
if [ ! -f rel/overlays/bin/migrate ]; then
  MIX_ENV=prod mix phx.gen.release --ecto
fi
```

Build the release:

```bash
MIX_ENV=prod mix release --overwrite
```

Run migrations:

```bash
_build/prod/rel/orange_base/bin/orange_base   eval 'OrangeBase.Release.migrate()'
```

```bash
_build/prod/rel/orange_base/bin/orange_base   eval 'OrangeBase.Release.migrate_tenants()'
```

Restart and verify:

```bash
sudo systemctl restart orange_base
sudo systemctl status orange_base --no-pager -l
sudo journalctl -u orange_base -n 100 --no-pager
```

## Production Deployment

Recommended request flow:

```text
Browser
   ↓ HTTPS
Nginx
   ↓ HTTP on localhost
Phoenix at 127.0.0.1:4000
```

Example public URL:

```text
https://orange.lakgiri.in
```

Useful service commands:

```bash
sudo systemctl start orange_base
sudo systemctl stop orange_base
sudo systemctl restart orange_base
sudo systemctl status orange_base --no-pager -l
sudo journalctl -u orange_base -f
```

Phoenix should listen internally on:

```text
127.0.0.1:4000
```

Nginx should expose ports `80` and `443`.

Before reloading Nginx:

```bash
sudo nginx -t
```

After a successful test:

```bash
sudo systemctl reload nginx
```

For the complete fresh-server procedure, see:

```text
OrangeBase_Fresh_Production_Installation.md
```

## Updating Production

```bash
cd /root/orange_base

set -a
source .env
set +a

git pull

mix deps.get --only prod
MIX_ENV=prod mix deps.compile
MIX_ENV=prod mix compile
```

Update assets:

```bash
if [ -f assets/package.json ]; then
  (
    cd assets
    npm ci
  )
fi

MIX_ENV=prod mix assets.deploy
```

Build and migrate:

```bash
MIX_ENV=prod mix release --overwrite

_build/prod/rel/orange_base/bin/orange_base   eval 'OrangeBase.Release.migrate()'

_build/prod/rel/orange_base/bin/orange_base   eval 'OrangeBase.Release.migrate_tenants()'
```

Restart:

```bash
sudo systemctl restart orange_base
sudo systemctl status orange_base --no-pager -l
```

## Troubleshooting

### Application status and logs

```bash
sudo systemctl status orange_base --no-pager -l
sudo journalctl -u orange_base -n 200 --no-pager
```

### Test Phoenix directly

```bash
curl -I http://127.0.0.1:4000
```

### Check ports

```bash
sudo ss -ltnp | grep -E ':(80|443|4000|5432)\b'
```

### Test the public site

```bash
curl -I https://orange.lakgiri.in
```

### Check Nginx errors

```bash
sudo tail -n 100 /var/log/nginx/error.log
```

### Wrong redirect hostname

```bash
grep '^PHX_HOST=' .env
sudo systemctl restart orange_base
sudo journalctl -u orange_base -n 20 --no-pager
```

### 502 Bad Gateway

```bash
curl -I http://127.0.0.1:4000
sudo systemctl status orange_base --no-pager -l
sudo journalctl -u orange_base -n 100 --no-pager
```

## Security Recommendations

- Run Phoenix behind Nginx
- Bind Phoenix to `127.0.0.1`
- Keep PostgreSQL inaccessible from the public internet
- Use strong database passwords
- Protect `.env` with restrictive permissions
- Enable HTTPS
- Use Cloudflare Full (strict), not Flexible
- Validate file uploads
- Restrict administrative APIs by role and tenant
- Add rate limits to login and public endpoints
- Back up PostgreSQL before migrations
- Monitor application and Nginx logs
- Prefer a dedicated non-root service account for hardened production deployments

## Backup

Create a PostgreSQL backup:

```bash
pg_dump   -h 127.0.0.1   -U orange_base   -d orange_base_prod   -Fc   -f orange_base_prod_$(date +%Y%m%d_%H%M%S).dump
```

Restore a backup:

```bash
pg_restore   -h 127.0.0.1   -U orange_base   -d orange_base_prod   --clean   --if-exists   orange_base_prod_TIMESTAMP.dump
```

Test backups regularly.

## Adding a New Module

Recommended workflow:

1. Create the context and schemas.
2. Add public and/or tenant migrations.
3. Register module enablement.
4. Add permission checks.
5. Add controllers and routes.
6. Add OpenAPI operations and schemas.
7. Add tests.
8. Add seed or setup data when required.
9. Run public and tenant migrations.
10. Update this README.

## Development Guidelines

- Keep modules isolated by context
- Centralise tenant-aware database logic
- Do not bypass tenant prefixes
- Add permissions to protected routes
- Document every new environment variable
- Add OpenAPI schemas for new endpoints
- Test public, authenticated, tenant, and permission flows
- Avoid hard-coded hostnames, credentials, tenant IDs, and service URLs
- Include migration and rollback notes for schema changes

## Roadmap

- Tenant administration interface
- Fine-grained permission editor
- Automated tenant provisioning
- Centralised audit logs
- Notifications and messaging
- Analytics dashboards
- API key authentication
- Rate limiting
- Metrics and observability
- Automated backup verification
- CI/CD deployment pipeline

## Contributing

Create a branch:

```bash
git checkout -b feature/your-feature
```

Format and test:

```bash
mix format
mix test
```

Commit and push:

```bash
git add .
git commit -m "Add your feature"
git push origin feature/your-feature
```

## Licence

Add the appropriate licence for the project.

```text
Copyright © 2026
All rights reserved.
```

Replace this section with MIT, Apache-2.0, GPL, or another licence when applicable.

## Maintainers

```text
Name:
Organisation:
Email:
Website:
```

## Acknowledgements

OrangeBase is built using Elixir, Erlang, Phoenix, Ecto, PostgreSQL, Oban, Bandit, and other open-source technologies.