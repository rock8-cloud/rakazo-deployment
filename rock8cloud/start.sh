#!/usr/bin/env bash
# Runs Rakazo's API, worker and web in one container on Rock8Cloud.
set -euo pipefail
umask 077

# Rock8Cloud passes the service address as PUBLIC_URL. For a custom domain set BETTER_AUTH_URL,
# the other origins follow it.
export BETTER_AUTH_URL="${BETTER_AUTH_URL:-${PUBLIC_URL:?PUBLIC_URL is not set}}"
export WEB_ORIGIN="${WEB_ORIGIN:-$BETTER_AUTH_URL}"
export API_URL="${API_URL:-$BETTER_AUTH_URL}"
host="${BETTER_AUTH_URL#*://}"
export RAKAZO_HOST="${RAKAZO_HOST:-${host%%[:/]*}}"

# The gateway appends the caller to X-Forwarded-For before the request reaches the pod.
export CLIENT_IP_HEADER="${CLIENT_IP_HEADER:-x-forwarded-for}"
export TRUSTED_PROXIES="${TRUSTED_PROXIES:-127.0.0.1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16}"

# Bot computers arrive later through a Rock8Cloud sandbox provider.
export SANDBOX_PROVIDER="${SANDBOX_PROVIDER:-}"

# Migrate, then start over without DATABASE_MIGRATION_URL: unset alone would leave it in this
# shell's original environment, which any process running as node can read from /proc.
if [[ "${1:-}" != serve ]]; then
  pnpm --filter @rakazo/api db:deploy
  exec env -u DATABASE_MIGRATION_URL bash "$0" serve
fi

# OWNER_EMAIL and OWNER_PASSWORD create the only account. Nobody else can sign up.
pnpm --filter @rakazo/api exec node dist/cli/bootstrap-owner.js
unset OWNER_PASSWORD
export SIGNUPS_ENABLED=false
export CONTENT_ENCRYPTION="${CONTENT_ENCRYPTION:-on}"

# A failed process restarts the whole container.
trap 'kill $(jobs -pr) 2>/dev/null || true; wait || true' EXIT
trap 'exit 143' TERM
trap 'exit 130' INT
pnpm --filter @rakazo/api start &
pnpm --filter @rakazo/worker start &
(
  node --input-type=module -e '
  for (let attempt = 0; attempt < 60; attempt++) {
    const ready = await fetch("http://127.0.0.1:3100/ready", { signal: AbortSignal.timeout(2000) }).then(r => r.ok).catch(() => false);
    if (ready) process.exit(0);
    await new Promise(resolve => setTimeout(resolve, 1000));
  }
  throw new Error("API did not become ready");
'
  # The web preview proxies the API on loopback and never needs the secrets.
  exec env -u DATABASE_URL -u ENCRYPTION_KEY -u ENCRYPTION_MASTER_KEYS -u OBJECT_STORAGE_SECRET_ACCESS_KEY \
    -u OBJECT_STORAGE_CERTIFICATE -u BETTER_AUTH_SECRET -u BOAT_API_KEY -u BOAT_OAUTH_CLIENT_SECRET \
    -u E2B_API_KEY -u DAYTONA_API_KEY \
    pnpm --filter @rakazo/web preview --host 0.0.0.0 --port 5173
) &
wait -n
exit 1
