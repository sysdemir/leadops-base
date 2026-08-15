#!/usr/bin/env bash

set -u

BASE_URL="${BASE_URL:-http://127.0.0.1:15678/webhook/leadops-intake}"
RUN_ID="$(date +%s)"

PASSED=0
FAILED=0

test_case() {
    local name="$1"
    local expected_http="$2"
    local expected_status="$3"
    local payload="$4"

    tmp="$(mktemp)"

    http_code="$(
        curl -s \
          -o "$tmp" \
          -w "%{http_code}" \
          -X POST "$BASE_URL" \
          -H 'Content-Type: application/json' \
          -d "$payload"
    )"

    body="$(cat "$tmp")"
    rm -f "$tmp"

    if [[ "$http_code" == "$expected_http" ]] &&
       echo "$body" | grep -q "\"status\":\"$expected_status\""; then

        printf "PASS  %-28s HTTP=%s status=%s\n" \
          "$name" "$http_code" "$expected_status"

        PASSED=$((PASSED + 1))
    else
        printf "FAIL  %-28s expected HTTP=%s status=%s\n" \
          "$name" "$expected_http" "$expected_status"

        printf "      actual HTTP=%s body=%s\n" \
          "$http_code" "$body"

        FAILED=$((FAILED + 1))
    fi
}

EXTERNAL_ID="smoke_${RUN_ID}"

test_case \
  "Valid lead" \
  "200" \
  "created" \
  "{
    \"external_id\":\"${EXTERNAL_ID}\",
    \"name\":\"Smoke Test\",
    \"email\":\"smoke@example.com\",
    \"source\":\"test\"
  }"

test_case \
  "Duplicate lead" \
  "200" \
  "duplicate" \
  "{
    \"external_id\":\"${EXTERNAL_ID}\",
    \"name\":\"Smoke Test\",
    \"email\":\"smoke@example.com\",
    \"source\":\"test\"
  }"

test_case \
  "Invalid email" \
  "400" \
  "invalid" \
  '{
    "name":"Broken Email",
    "email":"not-an-email",
    "source":"test"
  }'

test_case \
  "Missing contact" \
  "400" \
  "invalid" \
  '{
    "name":"No Contact",
    "company":"Example Ltd",
    "source":"test"
  }'

AUTO_EMAIL="auto_${RUN_ID}@example.com"

test_case \
  "Generated dedupe key" \
  "200" \
  "created" \
  "{
    \"name\":\"Auto ID Lead\",
    \"email\":\"${AUTO_EMAIL}\",
    \"source\":\"test\"
  }"

echo
echo "=============================="
echo "LeadOps Smoke Test"
echo "PASS: $PASSED"
echo "FAIL: $FAILED"
echo "=============================="

if [[ "$FAILED" -gt 0 ]]; then
    exit 1
fi
