#!/usr/bin/env bash
set -euo pipefail

# Build the runtime-only env file from the existing private rola config. The
# source is deliberately fixed: do not add a second credential owner here.
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SECRETS_DIR="${ROLA_SECRETS_DIR:-/Users/plusxii/Zitui/secrets}"
OPTIONS_JSON="${SECRETS_DIR}/rola-ebo-options.json"
LEGACY_ENV="${SECRETS_DIR}/rola-ebo.env"
OUT="${ROOT_DIR}/data/options.json"

if [[ ! -f "$OPTIONS_JSON" ]]; then
  echo "missing private options file: $OPTIONS_JSON" >&2
  exit 2
fi

command -v jq >/dev/null 2>&1 || {
  echo "jq is required to read the private EBO options file" >&2
  exit 2
}

env_value() {
  local key="$1"
  [[ -f "$LEGACY_ENV" ]] || return 0
  sed -n "s/^${key}=//p" "$LEGACY_ENV" | head -1 | sed -E "s/^(['\"])(.*)\1$/\2/"
}

json_or_env() {
  local json_key="$1" env_key="$2" value
  value="$(jq -r --arg key "$json_key" '.[$key] // empty' "$OPTIONS_JSON")"
  [[ -n "$value" ]] && { printf '%s' "$value"; return; }
  env_value "$env_key"
}

# The old rola config contains TUTK/RDT credentials. It is intentionally not
# guessed or translated into Enabot account credentials. Add the four
# ha-enabot fields to that same private config set when preparing the cutover.
email="$(json_or_env email EBO_EMAIL)"
password="$(json_or_env password EBO_PASSWORD)"
payload_key="$(json_or_env payload_key EBO_PAYLOAD_KEY)"
sign_key="$(json_or_env sign_key EBO_SIGN_KEY)"
missing=()
[[ -n "$email" ]] || missing+=("email")
[[ -n "$password" ]] || missing+=("password")
[[ -n "$payload_key" ]] || missing+=("payload_key")
[[ -n "$sign_key" ]] || missing+=("sign_key")
if (( ${#missing[@]} )); then
  echo "private options file is missing ha-enabot field(s): ${missing[*]}" >&2
  echo "the existing legacy TUTK/RDT fields were not translated" >&2
  exit 3
fi

mkdir -p "$(dirname -- "$OUT")" "$ROOT_DIR/data"
umask 077
api_token="$(json_or_env api_token EBO_API_TOKEN)"
if [[ -z "$api_token" && -f "$ROOT_DIR/data/api_token" ]]; then
  api_token="$(<"$ROOT_DIR/data/api_token")"
fi
if [[ -z "$api_token" ]]; then
  api_token="$(openssl rand -hex 24)"
  printf '%s\n' "$api_token" > "$ROOT_DIR/data/api_token"
fi

host_ip="${EBO_HOST_IP:-$(json_or_env host_ip EBO_HOST_IP)}" 
region="$(json_or_env region EBO_REGION)"
host="$(json_or_env host EBO_HOST)"
robot_id="$(json_or_env robot_id EBO_ROBOT_ID)"
# Keep the upstream defaults when the private files omit optional deployment hints.
[[ -n "$region" ]] || region='GB'
[[ -n "$host" ]] || host='ebox-eu.enabotserverintl.com'

# Read the legacy env only to preserve non-secret deployment hints that were
# already owned by rola. Credentials always come from the JSON fields above.
tmp="${OUT}.tmp.$$"
jq -n \
  --arg email "$email" \
  --arg password "$password" \
  --arg payload_key "$payload_key" \
  --arg sign_key "$sign_key" \
  --arg api_token "$api_token" \
  --arg region "$region" \
  --arg host "$host" \
  --arg host_ip "$host_ip" \
  --arg robot_id "$robot_id" \
  '{email:$email,password:$password,payload_key:$payload_key,sign_key:$sign_key,api_token:$api_token,region:$region,host:$host,host_ip:$host_ip,mcp:true} + (if $robot_id != "" then {robot_id:$robot_id} else {} end)' > "$tmp"
chmod 600 "$tmp"
mv "$tmp" "$OUT"
chmod 600 "$OUT"
echo "prepared runtime options: $OUT (credentials omitted from output)"
