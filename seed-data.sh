#!/usr/bin/env bash
# Usage: BASE_URL=http://localhost:80 bash seed-data.sh
# Run once against microservices, then again against the monolith before each test suite.
# Requires: curl, jq

set -e
BASE_URL="${BASE_URL:-http://localhost:80}"
OUT_DIR="src/test/resources"
mkdir -p "$OUT_DIR"

echo "Seeding against $BASE_URL"

# Get admin JWT
ADMIN_JWT=$(curl -sf -X POST "$BASE_URL/api/v1/auth/authenticate" \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@dutydesk.com","password":"Admin-1"}' | jq -r '.token')
echo "Admin authenticated."

# Register 20 test participants and collect their UUIDs + JWTs
echo "executorId,jwt" > "$OUT_DIR/participants.csv"
for i in $(seq 1 20); do
  EMAIL="loadtest$i@dutydesk.com"
  PASSWORD="LoadTest1!"

  curl -sf -X POST "$BASE_URL/api/v1/auth/register" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\",\"firstName\":\"Load\",\"lastName\":\"Test$i\"}" > /dev/null || true

  RESPONSE=$(curl -sf -X POST "$BASE_URL/api/v1/auth/authenticate" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")
  JWT=$(echo "$RESPONSE" | jq -r '.token')

  ID=$(curl -sf "$BASE_URL/api/v1/participants/me" \
    -H "Authorization: Bearer $JWT" | jq -r '.id')

  echo "$ID,$JWT" >> "$OUT_DIR/participants.csv"
  echo "  Participant $i: $ID"
done

# Create 10 templates
echo "templateId" > "$OUT_DIR/templates.csv"
for i in $(seq 1 10); do
  ID=$(curl -sf -X POST "$BASE_URL/api/v1/templates" \
    -H "Authorization: Bearer $ADMIN_JWT" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"LoadTest Template $i\",\"description\":\"Template for load testing\"}" | jq -r '.id')
  echo "$ID" >> "$OUT_DIR/templates.csv"
  echo "  Template $i: $ID"
done

echo "Done. participants.csv and templates.csv written to $OUT_DIR/"
