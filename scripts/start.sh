#!/usr/bin/env bash
set -Eeuo pipefail

REPOSITORY_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPOSITORY_ROOT"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker was not found. Install Docker Desktop or Docker Engine, start it, and try again." >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "Docker Compose v2 is required. Update Docker Desktop or install the Compose plugin." >&2
  exit 1
fi

if [[ ! -f .env ]]; then
  cp .env.example .env
fi

get_env_value() {
  local key="$1"
  local line
  line="$(grep -m 1 -E "^$key=" .env || true)"
  if [[ -z "$line" ]]; then
    echo "The .env file is missing '$key'. Compare it with .env.example." >&2
    exit 1
  fi

  local value="$line"
  value="${line#*=}"
  value="${value%\"}"
  value="${value#\"}"
  printf '%s' "$value"
}

set_env_value() {
  local key="$1"
  local value="$2"
  if [[ "$OSTYPE" == darwin* ]]; then
    sed -i '' "s|^$key=.*$|$key=\"$value\"|" .env
  else
    sed -i "s|^$key=.*$|$key=\"$value\"|" .env
  fi
}

new_random_secret() {
  if ! command -v openssl >/dev/null 2>&1; then
    echo "OpenSSL is required to generate secure local secrets." >&2
    exit 1
  fi
  openssl rand -base64 32 | tr '/+' '_-' | tr -d '=\n'
}

is_template_value() {
  local key="$1"
  local value="$2"
  case "$key:$value" in
    "POSTGRES_PASSWORD:LocalOnlyChangeThisPostgresPassword" | \
    "Jwt__Key:ReplaceWithAtLeast32BytesOfCryptographicallyRandomData" | \
    "SeedData__AdminPassword:LocalOnlyAdmin!ChangeMe2026" | \
    "SeedData__TeacherPassword:LocalOnlyTeacher!ChangeMe2026" | \
    "SeedData__StudentPassword:LocalOnlyStudent!ChangeMe2026")
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

GENERATED_SECRETS=0
for key in POSTGRES_PASSWORD Jwt__Key SeedData__AdminPassword SeedData__TeacherPassword SeedData__StudentPassword; do
  current_value="$(get_env_value "$key")"
  if is_template_value "$key" "$current_value"; then
    set_env_value "$key" "$(new_random_secret)"
    GENERATED_SECRETS=1
  fi
done

if [[ "$GENERATED_SECRETS" -eq 1 ]]; then
  echo "Created or secured .env with fresh random local secrets."
fi

echo "Building and starting the Assignment Management System..."
if ! docker compose up --build --detach --wait --wait-timeout 180; then
  echo "Startup failed. Recent container logs follow:" >&2
  docker compose logs --tail 100 || true
  exit 1
fi

docker compose ps
echo
echo "The application is running:"
echo "  Frontend:  http://localhost:8080"
echo "  Swagger:   http://localhost:8080/swagger"
echo "  Readiness: http://localhost:8080/health/ready"
echo

if [[ "$GENERATED_SECRETS" -eq 1 ]]; then
  echo "Local demo accounts (save these passwords):"
  echo "  Admin:   admin@school.com   / $(get_env_value SeedData__AdminPassword)"
  echo "  Teacher: teacher@school.com / $(get_env_value SeedData__TeacherPassword)"
  echo "  Student: student@school.com / $(get_env_value SeedData__StudentPassword)"
  echo
else
  echo "Your existing .env was preserved. Existing demo credentials are stored in .env."
fi

echo "Stop the application with: docker compose down"
echo "To permanently reset this local demo database: docker compose down --volumes"
