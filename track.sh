#!/usr/bin/env bash
# Called by action.yml. Reads EZSTAT_* env vars, posts one datapoint to EzStat.
set -uo pipefail

fail() {
  if [[ "${EZSTAT_FAIL:-false}" == "true" ]]; then echo "::error title=EzStat::$1"; exit 1; fi
  echo "::warning title=EzStat::$1 (fail-on-error is false, continuing)"
  exit 0
}
out() { if [[ -n "${GITHUB_OUTPUT:-}" ]]; then echo "$1" >> "$GITHUB_OUTPUT"; fi; }

[[ -n "${EZSTAT_API_KEY:-}" ]] || { out "status=000"; fail "api-key is empty. Add an EZSTAT_API_KEY repository secret."; }
stat="${EZSTAT_STAT:-}"
[[ "$stat" =~ ^[A-Za-z0-9_.-]{1,128}$ ]] || { out "status=000"; fail "stat '$stat' is invalid: use letters, numbers, _ - . (max 128)."; }

count="${EZSTAT_COUNT:-}"; value="${EZSTAT_VALUE:-}"
if [[ -n "$count" && -n "$value" ]]; then out "status=000"; fail "set count or value, not both."; fi
if [[ -z "$count" && -z "$value" ]]; then count=1; fi

if [[ -n "$count" ]]; then
  [[ "$count" =~ ^[1-9][0-9]*$ ]] || { out "status=000"; fail "count must be a positive integer."; }
  kind=count; body="{\"count\": $count"
else
  [[ "$value" =~ ^-?[0-9]+(\.[0-9]+)?([eE][-+]?[0-9]+)?$ ]] || { out "status=000"; fail "value must be a number."; }
  kind=value; body="{\"value\": $value"
fi
if [[ -n "${EZSTAT_TS:-}" ]]; then
  [[ "$EZSTAT_TS" =~ ^[0-9]{9,10}$ ]] || { out "status=000"; fail "timestamp must be Unix seconds (not milliseconds)."; }
  body="$body, \"timestamp\": $EZSTAT_TS"
fi
if [[ -n "${EZSTAT_IKEY:-}" ]]; then
  ikey_json=$(printf '%s' "$EZSTAT_IKEY" | sed 's/\\/\\\\/g; s/"/\\"/g')
  body="$body, \"ikey\": \"$ikey_json\""
fi
body="$body}"

base="${EZSTAT_BASE:-https://api.ezstat.dev}"
url="${base%/}/api/v1/stats/$stat/$kind"
resp_file=$(mktemp)
status=$(curl -sS -o "$resp_file" -w '%{http_code}' -m 15 \
  -A "ezstat-github-action/1.0" -X POST "$url" \
  -H "Authorization: Bearer $EZSTAT_API_KEY" -H "Content-Type: application/json" \
  --data "$body" 2>/dev/null) || status="000"
resp=$(head -c 500 "$resp_file"); rm -f "$resp_file"
out "status=$status"

if [[ "$status" == "200" ]]; then
  echo "EzStat: recorded $kind for '$stat'"
  exit 0
elif [[ "$status" == "000" ]]; then
  fail "could not reach EzStat (timeout or network error). The point may or may not have landed."
else
  fail "EzStat answered HTTP $status: $resp"
fi
