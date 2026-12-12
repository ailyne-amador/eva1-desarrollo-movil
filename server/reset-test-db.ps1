$ErrorActionPreference = "Stop"

$composeFile = Join-Path $PSScriptRoot "..\docker-compose.test.yml"
if (-not (Test-Path -LiteralPath $composeFile)) {
  throw "Test Compose file not found: $composeFile"
}

# shortcut: truncates the current app tables; update this list when adding persistent models.
& docker compose -f $composeFile exec -T db-test psql -U eva1_test -d tasks_test -c 'TRUNCATE TABLE "tasks", "refresh_tokens", "users" RESTART IDENTITY CASCADE;'
if ($LASTEXITCODE -ne 0) {
  throw "Could not reset the isolated test database (exit code $LASTEXITCODE)."
}
