# Seed test data against the monolith.
#
# Required env vars:
#   ADMIN_EMAIL     — email of an existing ADMIN participant (e.g. "orest@gmail.com")
#   ADMIN_PASSWORD  — password for that admin account
#
# Optional:
#   BASE_URL        — target base URL (default: http://localhost:8080)
#
# Usage:
#   $env:ADMIN_EMAIL = "orest@gmail.com"
#   $env:ADMIN_PASSWORD = "yourpassword"
#   $env:BASE_URL = "http://localhost:8080"
#   .\seed-data.ps1

$ErrorActionPreference = "Stop"
$BASE_URL       = if ($env:BASE_URL)       { $env:BASE_URL }       else { "http://localhost:8080" }
$ADMIN_EMAIL    = if ($env:ADMIN_EMAIL)    { $env:ADMIN_EMAIL }    else { "" }
$ADMIN_PASSWORD = if ($env:ADMIN_PASSWORD) { $env:ADMIN_PASSWORD } else { "" }
$OUT_DIR        = "src/test/resources"

if (-not $ADMIN_EMAIL -or -not $ADMIN_PASSWORD) {
    Write-Error "ADMIN_EMAIL and ADMIN_PASSWORD are required.`nSet them before running:`n  `$env:ADMIN_EMAIL = 'orest@gmail.com'`n  `$env:ADMIN_PASSWORD = 'yourpassword'"
    exit 1
}

New-Item -ItemType Directory -Force -Path $OUT_DIR | Out-Null
Write-Host "Seeding against $BASE_URL"

# POST /api/v1/auth/jwt  body: {email, password}  → {id, fullName, email, role, jwt}
function Invoke-Login($email, $password) {
    return Invoke-RestMethod -Method Post -Uri "$BASE_URL/api/v1/auth/jwt" `
        -ContentType "application/json" `
        -Body "{`"email`":`"$email`",`"password`":`"$password`"}"
}

# POST /api/v1/participants  body: {fullName, email, password}  → UUID (201)
# Requires ADMIN role. Silently ignores errors (e.g. participant already exists).
function Register-Participant($adminJwt, $email, $password, $fullName) {
    try {
        Invoke-RestMethod -Method Post -Uri "$BASE_URL/api/v1/participants" `
            -Headers @{ Authorization = "Bearer $adminJwt" } `
            -ContentType "application/json" `
            -Body "{`"fullName`":`"$fullName`",`"email`":`"$email`",`"password`":`"$password`"}" | Out-Null
    } catch { }
}

# Admin login
$adminResp = Invoke-Login $ADMIN_EMAIL $ADMIN_PASSWORD
$ADMIN_JWT  = $adminResp.jwt
Write-Host "Admin authenticated (id=$($adminResp.id))."

# 20 test participants
# Password must contain only: Latin letters, digits, _, -, &  (per PasswordValidator)
"executorId,jwt" | Set-Content "$OUT_DIR/participants.csv"
foreach ($i in 1..20) {
    $email    = "loadtest$i@dutydesk.com"
    $password = "LoadTest1-"
    $fullName = "Load Test$i"

    Register-Participant $ADMIN_JWT $email $password $fullName

    # Login response includes the participant id — no extra round-trip needed
    # POST /api/v1/auth/jwt returns {id, fullName, email, role, jwt}
    $loginResp = Invoke-Login $email $password
    $id  = $loginResp.id
    $jwt = $loginResp.jwt

    "$id,$jwt" | Add-Content "$OUT_DIR/participants.csv"
    Write-Host "  Participant ${i}: $id"
}

# 10 templates
# POST /api/v1/templates returns a plain UUID string — not {id: ...} — requires ADMIN
"templateId" | Set-Content "$OUT_DIR/templates.csv"
foreach ($i in 1..10) {
    $id = Invoke-RestMethod -Method Post -Uri "$BASE_URL/api/v1/templates" `
        -Headers @{ Authorization = "Bearer $ADMIN_JWT" } `
        -ContentType "application/json" `
        -Body "{`"name`":`"LoadTest Template $i`",`"description`":`"Template for load testing`"}"

    "$id" | Add-Content "$OUT_DIR/templates.csv"
    Write-Host "  Template ${i}: $id"
}

Write-Host "Done. participants.csv and templates.csv written to $OUT_DIR/"
