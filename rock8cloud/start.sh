#!/usr/bin/env bash
set -euo pipefail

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

# "render" runs the owner bootstrap and closes signups without Railway's computer environment.
exec bash infra/railway/start.sh migrate render
