# OrangeBase Phoenix — Fresh Production Installation

This guide installs **OrangeBase as a standalone Phoenix production application** on a fresh Ubuntu server.

## Final deployment layout

| Item | Value |
|---|---|
| Project directory | `/root/orange_base` |
| Release name | `orange_base` |
| Linux service user | `root` |
| Public domain | `orange.lakgiri.in` |
| Phoenix internal address | `127.0.0.1:4000` |
| Database | PostgreSQL |
| Database name | `orange_base_prod` |
| Database user | `orange_base` |
| Reverse proxy | Nginx |
| Public SSL | Let’s Encrypt |
| Optional CDN/proxy | Cloudflare with Full (strict) |

> This guide uses the same root-based layout as the current OrangeBase deployment. A dedicated non-root application user is preferable for a new security-hardened deployment.

---

## 1. Set installation variables

Start a root shell:

```bash
sudo -i
```

Set the deployment values:

```bash
export APP_NAME="orange_base"
export APP_DIR="/root/orange_base"
export APP_DOMAIN="orange.lakgiri.in"
export APP_PORT="4000"

export DATABASE_NAME="orange_base_prod"
export DATABASE_USER="orange_base"
export DATABASE_HOST="127.0.0.1"
```

Confirm them:

```bash
printf '%s\n' \
  "Application: $APP_NAME" \
  "Directory:   $APP_DIR" \
  "Domain:      $APP_DOMAIN" \
  "Port:        $APP_PORT" \
  "Database:    $DATABASE_NAME"
```

---

## 2. Install operating-system packages

```bash
apt update
apt upgrade -y
```

Install the required packages:

```bash
apt install -y \
  postgresql \
  postgresql-contrib \
  nginx \
  certbot \
  build-essential \
  autoconf \
  m4 \
  libncurses-dev \
  libssl-dev \
  libssh-dev \
  unixodbc-dev \
  git \
  curl \
  openssl \
  python3 \
  ca-certificates
```

Enable PostgreSQL and Nginx:

```bash
systemctl enable --now postgresql
systemctl enable --now nginx
```

Verify both services:

```bash
systemctl status postgresql --no-pager
systemctl status nginx --no-pager
```

Check whether port `4000` is free:

```bash
ss -ltnp | grep ':4000 ' || echo "Port 4000 is available"
```

---

## 3. Install Erlang and Elixir with mise

Install mise:

```bash
curl https://mise.run | sh
```

Enable mise for Bash:

```bash
echo 'eval "$($HOME/.local/bin/mise activate bash)"' >> ~/.bashrc
eval "$($HOME/.local/bin/mise activate bash)"
```

Create a global mise configuration:

```bash
mkdir -p /root/.config/mise

cat > /root/.config/mise/config.toml <<'EOF'
[tools]
erlang = { version = "27.3.4.8", install_env = { KERL_CONFIGURE_OPTIONS = "--without-javac --without-wx" } }
elixir = "1.17.3-otp-26"
EOF
```

Trust and install:

```bash
mise trust /root/.config/mise/config.toml
mise install
```

Verify Erlang:

```bash
erl -noshell -eval '
io:format("OTP: ~s~nERTS: ~s~n", [
  erlang:system_info(otp_release),
  erlang:system_info(version)
]),
halt().
'
```

Verify Elixir:

```bash
elixir --version
mix --version
```

Install Hex and Rebar:

```bash
mix local.hex --force
mix local.rebar --force
```

The Phoenix project generator is optional for deployment. Install it only when needed:

```bash
mix archive.install hex phx_new 1.8.5 --force
mix phx.new --version
```

> The `phx.new` version is the project generator version. The Phoenix version used by OrangeBase is defined in `mix.exs` and `mix.lock`.

---

## 4. Copy or clone the OrangeBase project

### Option A — Clone from Git

```bash
git clone YOUR_REPOSITORY_URL "$APP_DIR"
cd "$APP_DIR"
```

### Option B — Copy an existing project

Copy the project to:

```text
/root/orange_base
```

Then enter the directory:

```bash
cd "$APP_DIR"
```

Confirm the application name:

```bash
grep -n 'app:' mix.exs | head
```

Check the main production dependencies:

```bash
mix deps | grep -E '^\* (phoenix|phoenix_live_view|ecto_sql|postgrex|oban)'
```

---

## 5. Create the PostgreSQL database

Generate a URL-safe hexadecimal database password:

```bash
DATABASE_PASSWORD="$(openssl rand -hex 24)"
```

Create the database user and database:

```bash
sudo -u postgres psql -v ON_ERROR_STOP=1 \
  --set=db_user="$DATABASE_USER" \
  --set=db_name="$DATABASE_NAME" \
  --set=db_password="$DATABASE_PASSWORD" <<'SQL'
CREATE USER :"db_user" WITH ENCRYPTED PASSWORD :'db_password';
CREATE DATABASE :"db_name" OWNER :"db_user";
GRANT ALL PRIVILEGES ON DATABASE :"db_name" TO :"db_user";
SQL
```

Test the connection:

```bash
PGPASSWORD="$DATABASE_PASSWORD" psql \
  -h "$DATABASE_HOST" \
  -U "$DATABASE_USER" \
  -d "$DATABASE_NAME" \
  -c "SELECT current_database(), current_user;"
```

Expected values:

```text
current_database: orange_base_prod
current_user:     orange_base
```

---

## 6. Create the production environment file

Generate the application secrets:

```bash
cd "$APP_DIR"

SECRET_KEY_BASE="$(mix phx.gen.secret)"
JWT_SECRET="$(openssl rand -hex 32)"
RELEASE_COOKIE="$(openssl rand -hex 32)"
```

Create `/root/orange_base/.env`:

```bash
cat > "$APP_DIR/.env" <<EOF
MIX_ENV=prod
PHX_HOST=${APP_DOMAIN}
PORT=${APP_PORT}
POOL_SIZE=10

DATABASE_URL=ecto://${DATABASE_USER}:${DATABASE_PASSWORD}@${DATABASE_HOST}/${DATABASE_NAME}

SECRET_KEY_BASE=${SECRET_KEY_BASE}
JWT_SECRET=${JWT_SECRET}
RELEASE_COOKIE=${RELEASE_COOKIE}
EOF
```

Protect the file:

```bash
chown root:root "$APP_DIR/.env"
chmod 600 "$APP_DIR/.env"
```

Check only non-secret values:

```bash
grep -E '^(MIX_ENV|PHX_HOST|PORT|POOL_SIZE)=' "$APP_DIR/.env"
```

Find any additional environment variables required by the application:

```bash
grep -RhoE \
  'System\.(get_env|fetch_env!)\("[A-Z0-9_]+"\)' \
  config lib |
sort -u
```

Add every required project-specific variable to `.env`.

Do not commit `.env`:

```bash
grep -qxF '.env' .gitignore || echo '.env' >> .gitignore
```

---

## 7. Configure Phoenix for Nginx

Open the production runtime configuration:

```bash
nano "$APP_DIR/config/runtime.exs"
```

The endpoint configuration should use `PHX_HOST` and bind Phoenix only to localhost:

```elixir
host = System.get_env("PHX_HOST") || "localhost"
port = String.to_integer(System.get_env("PORT") || "4000")

config :orange_base, OrangeBaseWeb.Endpoint,
  url: [host: host, port: 443, scheme: "https"],
  http: [
    ip: {127, 0, 0, 1},
    port: port
  ],
  secret_key_base: secret_key_base
```

Confirm that the IP address is not hard-coded:

```bash
grep -RnsE '46\.62\.197\.103|url:|PHX_HOST|ip:' \
  config/runtime.exs \
  config/prod.exs \
  config/config.exs
```

`PHX_HOST` must be:

```text
orange.lakgiri.in
```

---

## 8. Load production environment variables

```bash
cd "$APP_DIR"

set -a
source .env
set +a
```

Verify:

```bash
printf '%s\n' \
  "MIX_ENV=$MIX_ENV" \
  "PHX_HOST=$PHX_HOST" \
  "PORT=$PORT"
```

Do not print `DATABASE_URL`, `SECRET_KEY_BASE`, `JWT_SECRET`, or `RELEASE_COOKIE`.

---

## 9. Download and compile dependencies

```bash
cd "$APP_DIR"

mix deps.get --only prod
MIX_ENV=prod mix deps.compile
MIX_ENV=prod mix compile
```

If the project contains `assets/package.json`, install its JavaScript dependencies before compiling assets:

```bash
if [ -f assets/package.json ]; then
  (
    cd assets
    npm ci
  )
fi
```

> Install Node.js and npm only when `assets/package.json` exists and the project actually requires npm.

Compile production assets:

```bash
MIX_ENV=prod mix assets.deploy
```

---

## 10. Generate the release support files

Generate release migration scripts only when they do not already exist:

```bash
if [ ! -f rel/overlays/bin/migrate ]; then
  MIX_ENV=prod mix phx.gen.release --ecto
fi
```

Confirm the generated files:

```bash
find rel -maxdepth 4 -type f -print | sort
```

---

## 11. Build the production release

```bash
MIX_ENV=prod mix release --overwrite
```

Confirm the release binaries:

```bash
ls -la "_build/prod/rel/${APP_NAME}/bin/"
```

Expected executables include:

```text
orange_base
server
migrate
```

---

## 12. Run database migrations

Reload the production environment before running release commands:

```bash
cd "$APP_DIR"

set -a
source .env
set +a
```

### OrangeBase release migrations

For the OrangeBase project with custom release helpers:

```bash
"_build/prod/rel/${APP_NAME}/bin/${APP_NAME}" \
  eval 'OrangeBase.Release.migrate()'
```

Run tenant migrations:

```bash
"_build/prod/rel/${APP_NAME}/bin/${APP_NAME}" \
  eval 'OrangeBase.Release.migrate_tenants()'
```

### Fallback when custom release helpers are unavailable

```bash
"_build/prod/rel/${APP_NAME}/bin/migrate"
```

Do not run both migration methods repeatedly. Use the custom OrangeBase release helpers when they exist.

---

## 13. Test the release manually

Start the release temporarily:

```bash
"_build/prod/rel/${APP_NAME}/bin/server"
```

In another terminal:

```bash
curl -I http://127.0.0.1:4000
```

A `200`, `302`, `401`, `403`, or application `404` confirms that Phoenix is responding.

Stop the foreground release with:

```text
Ctrl+C
```

Confirm that no manual process remains:

```bash
ss -ltnp | grep ':4000 ' || echo "Port 4000 is free"
```

---

## 14. Create the systemd service

Create `/etc/systemd/system/orange_base.service`:

```bash
cat > /etc/systemd/system/orange_base.service <<'EOF'
[Unit]
Description=OrangeBase Phoenix Application
After=network-online.target postgresql.service
Wants=network-online.target
Requires=postgresql.service

[Service]
Type=simple
User=root
Group=root

WorkingDirectory=/root/orange_base
Environment=HOME=/root
Environment=MIX_ENV=prod
EnvironmentFile=/root/orange_base/.env

ExecStart=/root/orange_base/_build/prod/rel/orange_base/bin/server

Restart=on-failure
RestartSec=5

TimeoutStartSec=60
TimeoutStopSec=30
KillSignal=SIGTERM
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
```

Reload systemd:

```bash
systemctl daemon-reload
```

Enable and start OrangeBase:

```bash
systemctl enable --now orange_base
```

Check the service:

```bash
systemctl status orange_base --no-pager -l
```

Check logs:

```bash
journalctl -u orange_base -n 100 --no-pager
```

Follow logs:

```bash
journalctl -u orange_base -f
```

Confirm Phoenix is listening only on localhost:

```bash
ss -ltnp | grep ':4000'
```

Expected:

```text
127.0.0.1:4000
```

Test it:

```bash
curl -I http://127.0.0.1:4000
```

---

## 15. Configure DNS before SSL

Create the following DNS record:

```text
Type: A
Name: orange
Value: YOUR_SERVER_PUBLIC_IP
```

When using Cloudflare, set the record temporarily to:

```text
DNS only — grey cloud
```

Verify public DNS:

```bash
dig +short orange.lakgiri.in A @1.1.1.1
```

It should return the server’s public IP before requesting the Let’s Encrypt certificate.

---

## 16. Create the initial HTTP Nginx configuration

Create the ACME challenge directory:

```bash
mkdir -p /var/www/certbot/.well-known/acme-challenge
chown -R www-data:www-data /var/www/certbot
```

Create `/etc/nginx/conf.d/orange_base.conf`:

```bash
cat > /etc/nginx/conf.d/orange_base.conf <<'EOF'
server {
    listen 80;
    listen [::]:80;

    server_name orange.lakgiri.in;

    client_max_body_size 50m;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        proxy_pass http://127.0.0.1:4000;
        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-Port $server_port;
        proxy_set_header X-Forwarded-Proto $scheme;

        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";

        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
        proxy_buffering off;
    }
}
EOF
```

Test Nginx before applying:

```bash
nginx -t
```

Apply the valid configuration:

```bash
systemctl reload nginx
```

Test routing:

```bash
curl -I -H "Host: orange.lakgiri.in" http://127.0.0.1
```

A redirect to `https://orange.lakgiri.in/` is expected when Phoenix `force_ssl` is enabled.

---

## 17. Obtain a browser-trusted Let’s Encrypt certificate

Request the certificate using the webroot method:

```bash
certbot certonly \
  --webroot \
  --webroot-path /var/www/certbot \
  -d orange.lakgiri.in
```

Confirm certificate files:

```bash
ls -la /etc/letsencrypt/live/orange.lakgiri.in/
```

Test automatic renewal:

```bash
certbot renew --dry-run
```

Verify the Certbot renewal timer:

```bash
systemctl status certbot.timer --no-pager
```

---

## 18. Configure final HTTPS Nginx proxy

Back up the HTTP-only configuration:

```bash
cp /etc/nginx/conf.d/orange_base.conf \
  /root/orange_base.conf.http-only.backup
```

Replace it with the final configuration:

```bash
cat > /etc/nginx/conf.d/orange_base.conf <<'EOF'
server {
    listen 80;
    listen [::]:80;

    server_name orange.lakgiri.in;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        return 301 https://$host$request_uri;
    }
}

server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;

    server_name orange.lakgiri.in;

    ssl_certificate /etc/letsencrypt/live/orange.lakgiri.in/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/orange.lakgiri.in/privkey.pem;

    client_max_body_size 50m;

    location / {
        proxy_pass http://127.0.0.1:4000;
        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header X-Forwarded-Port 443;

        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";

        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
        proxy_buffering off;
    }
}
EOF
```

Test the complete Nginx configuration:

```bash
nginx -t
```

Reload only after a successful test:

```bash
systemctl reload nginx
```

Test local HTTPS routing:

```bash
curl -I \
  --resolve orange.lakgiri.in:443:127.0.0.1 \
  https://orange.lakgiri.in/
```

Test public HTTPS:

```bash
curl -I https://orange.lakgiri.in/
```

Verify the certificate:

```bash
echo | openssl s_client \
  -connect orange.lakgiri.in:443 \
  -servername orange.lakgiri.in 2>/dev/null |
openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

The Subject Alternative Name must contain:

```text
DNS:orange.lakgiri.in
```

---

## 19. Optional Cloudflare configuration

After direct HTTPS works with the Let’s Encrypt certificate:

1. Change the `orange` DNS record from **DNS only** to **Proxied**.
2. Set SSL/TLS encryption mode to **Full (strict)**.
3. Keep Universal SSL enabled.
4. Do not use Flexible mode.

Verify Cloudflare proxying:

```bash
curl -sSI https://orange.lakgiri.in/ |
grep -Ei 'HTTP/|server:|cf-ray|location:'
```

A proxied response normally includes:

```text
server: cloudflare
cf-ray: ...
```

---

## 20. Firewall configuration

When UFW is used:

```bash
ufw allow OpenSSH
ufw allow 'Nginx Full'
ufw enable
ufw status
```

Do not expose port `4000` publicly. Phoenix should be reachable only through Nginx.

---

## 21. Final verification checklist

### Services

```bash
systemctl status postgresql --no-pager
systemctl status nginx --no-pager
systemctl status orange_base --no-pager -l
```

### Listening ports

```bash
ss -ltnp | grep -E ':(80|443|4000|5432)\b'
```

Expected:

```text
80     Nginx
443    Nginx
4000   Phoenix on 127.0.0.1 only
5432   PostgreSQL
```

### Phoenix direct test

```bash
curl -I http://127.0.0.1:4000
```

### Nginx HTTP test

```bash
curl -I http://orange.lakgiri.in/
```

Expected:

```text
location: https://orange.lakgiri.in/
```

### Public HTTPS test

```bash
curl -I https://orange.lakgiri.in/
```

### Logs

```bash
journalctl -u orange_base -n 100 --no-pager
tail -n 100 /var/log/nginx/error.log
```

---

## 22. Future OrangeBase deployments

Enter the project and load the production environment:

```bash
cd /root/orange_base

set -a
source .env
set +a
```

Pull or copy the updated source code:

```bash
git pull
```

Update dependencies and compile:

```bash
mix deps.get --only prod
MIX_ENV=prod mix deps.compile
MIX_ENV=prod mix compile
```

Install JavaScript dependencies only when needed:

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

Build the new release:

```bash
MIX_ENV=prod mix release --overwrite
```

Run public-schema migrations:

```bash
_build/prod/rel/orange_base/bin/orange_base \
  eval 'OrangeBase.Release.migrate()'
```

Run tenant migrations:

```bash
_build/prod/rel/orange_base/bin/orange_base \
  eval 'OrangeBase.Release.migrate_tenants()'
```

Restart only OrangeBase:

```bash
systemctl restart orange_base
```

Verify:

```bash
systemctl status orange_base --no-pager -l
journalctl -u orange_base -n 100 --no-pager
curl -I https://orange.lakgiri.in/
```

---

## 23. Common service commands

```bash
systemctl start orange_base
systemctl stop orange_base
systemctl restart orange_base
systemctl status orange_base --no-pager -l
journalctl -u orange_base -f
```

Reload Nginx after configuration changes:

```bash
nginx -t && systemctl reload nginx
```

---

## 24. Troubleshooting

### Phoenix service fails to start

```bash
systemctl status orange_base --no-pager -l
journalctl -u orange_base -n 200 --no-pager
```

Confirm environment-file access:

```bash
systemctl cat orange_base
ls -l /root/orange_base/.env
```

### Wrong HTTPS redirect host

Check:

```bash
grep '^PHX_HOST=' /root/orange_base/.env
```

It must be:

```text
PHX_HOST=orange.lakgiri.in
```

Restart only OrangeBase:

```bash
systemctl restart orange_base
```

Confirm the startup URL:

```bash
journalctl -u orange_base -n 20 --no-pager
```

### Nginx shows 502 Bad Gateway

Check Phoenix:

```bash
curl -I http://127.0.0.1:4000
systemctl status orange_base --no-pager -l
journalctl -u orange_base -n 100 --no-pager
```

Check the proxy target:

```bash
grep -n 'proxy_pass' /etc/nginx/conf.d/orange_base.conf
```

It must be:

```text
proxy_pass http://127.0.0.1:4000;
```

### Browser says certificate is not secure

Verify the certificate and hostname:

```bash
echo | openssl s_client \
  -connect orange.lakgiri.in:443 \
  -servername orange.lakgiri.in 2>/dev/null |
openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

For direct browser access, use a publicly trusted Let’s Encrypt certificate.

When using Cloudflare, use:

```text
DNS: Proxied
SSL mode: Full (strict)
```

### Nginx configuration error

Never reload Nginx after a failed test:

```bash
nginx -t
```

Restore the backup:

```bash
cp /root/orange_base.conf.http-only.backup \
  /etc/nginx/conf.d/orange_base.conf

nginx -t
systemctl reload nginx
```

---

## 25. Commands intentionally removed from the original history

The following were not included as installation steps because they were errors, duplicates, or troubleshooting-only commands:

- Incorrect path: `./build/prod/...` instead of `./_build/prod/...`
- Repeated `source .env` commands
- Repeated release builds without source changes
- Repeated migration commands
- The broken Nginx heredoc
- Duplicate Nginx file creation
- The duplicate `create_notices` migration repair
- Manual `bin/server` execution after systemd was enabled
- Repeated `history`, `ls`, `cat`, and status checks
- Cloudflare Origin certificate reuse, because this fresh-install guide uses a browser-trusted Let’s Encrypt certificate
