#!/usr/bin/env bash

set -Eeuo pipefail

project=retenscope-college-demo
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
marker="$root/.college-demo-bundle"
env_file="$root/.college-demo.env"
image_archive="$root/images.tar.gz"
socket="$root/run/http.sock"
images=(
  "$project/api:bundle"
  "$project/ml-service:bundle"
  "$project/ui:bundle"
  "$project/sqlserver:bundle"
  "$project/redis:bundle"
)

compose() {
  local selected_env="$root/.env.example"
  if [[ -f "$env_file" ]]; then
    selected_env="$env_file"
  fi
  env -u MSSQL_SA_PASSWORD -u ML_SERVICE_BASE_URL docker compose \
    --project-name "$project" --env-file "$selected_env" \
    -f "$root/docker-compose.yml" -f "$root/deploy/college-demo.compose.yml" "$@"
}

require_bundle() {
  if [[ ! -f "$marker" ]] || [[ "$(< "$marker")" != "$project" ]]; then
    printf 'Run this command from the extracted college demo bundle.\n' >&2
    exit 1
  fi
}

require_amd64() {
  local arch
  arch="$(docker info --format '{{.Architecture}}')"
  case "$arch" in
    x86_64|amd64) ;;
    *) printf 'The demo requires a Linux amd64 Docker host. Detected %s.\n' "$arch" >&2; exit 1 ;;
  esac
}

alias_base_image() {
  local source="$1" target="$2"
  if ! docker image inspect "$source" >/dev/null 2>&1; then
    docker pull --platform linux/amd64 "$source"
  fi
  docker image tag "$source" "$target"
}

pack() (
  local output="${1:-$project.tar}" temp bundle
  if [[ "$output" != /* ]]; then
    output="$PWD/$output"
  fi
  if [[ -e "$output" || -L "$output" ]]; then
    printf 'Output already exists: %s\n' "$output" >&2
    exit 1
  fi

  require_amd64
  compose build api ml-service ui
  alias_base_image mcr.microsoft.com/mssql/server:2022-latest "$project/sqlserver:bundle"
  alias_base_image redis:7-alpine "$project/redis:bundle"

  umask 077
  temp="$(mktemp -d -- "$(dirname -- "$output")/.college-demo-pack.XXXXXXXX")"
  trap 'find "$temp" -depth -delete' EXIT
  bundle="$temp/$project"
  mkdir -p "$bundle/DB" "$bundle/deploy" "$bundle/scripts"
  cp -- "$root/docker-compose.yml" "$root/.env.example" "$bundle/"
  cp -- "$root/deploy/college-demo.compose.yml" "$root/deploy/college-demo.nginx.conf" "$bundle/deploy/"
  cp -- "$root/scripts/college-demo.sh" "$root/scripts/restore-db.sh" "$bundle/scripts/"
  cp -- "$root/DB/ChurnPredictionDB.bak" "$bundle/DB/"
  chmod 644 "$bundle/scripts/restore-db.sh" "$bundle/DB/ChurnPredictionDB.bak"
  printf '%s\n' "$project" > "$bundle/.college-demo-bundle"
  docker image save "${images[@]}" | gzip -1 > "$bundle/images.tar.gz"
  tar -cf "$output" -C "$temp" "$project"
  printf 'Bundle ready: %s\n' "$output"
)

up() {
  require_bundle
  require_amd64
  local engine_version
  engine_version="$(docker version --format '{{.Server.Version}}')"
  if ! [[ "$engine_version" =~ ^([0-9]+)\. ]] || (( BASH_REMATCH[1] < 28 )); then
    printf 'The isolated network requires Docker Engine 28 or newer. Detected %s.\n' "$engine_version" >&2
    exit 1
  fi
  compose config --quiet
  umask 077
  mkdir -p -- "$root/run"
  if [[ ! -f "$env_file" ]]; then
    local password
    password="$(openssl rand -hex 24)"
    (set -o noclobber; printf 'MSSQL_SA_PASSWORD=RetenA1_%s\n' "$password" > "$env_file")
  fi
  if [[ -f "$image_archive" ]]; then
    docker image load -i "$image_archive"
    unlink "$image_archive"
  fi
  compose up -d --no-build --pull never
  compose ps -a
  printf '\nSSH forwarding socket: %s\n' "$socket"
}

remove_bundle_file() {
  local file="$root/$1"
  if [[ -f "$file" || -S "$file" || -L "$file" ]]; then
    unlink "$file"
  fi
}

destroy() {
  require_bundle
  compose down --volumes
  local image
  for image in "${images[@]}"; do
    if docker image inspect "$image" >/dev/null 2>&1; then
      docker image rm "$image"
    fi
  done

  local file
  for file in \
    run/http.sock images.tar.gz .college-demo.env \
    DB/ChurnPredictionDB.bak deploy/college-demo.compose.yml deploy/college-demo.nginx.conf \
    scripts/restore-db.sh scripts/college-demo.sh docker-compose.yml .env.example .college-demo-bundle
  do
    remove_bundle_file "$file"
  done

  local directory
  for directory in "$root"/{DB,deploy,scripts,run} "$root"; do
    if [[ -d "$directory" ]] && ! rmdir -- "$directory" 2>/dev/null; then
      printf 'Directory kept because it contains other files: %s\n' "$directory"
    fi
  done
  printf 'Removed the college demo containers, network, database volume, and image tags.\n'
}

case "${1:-}" in
  pack) pack "${2:-}" ;;
  up) up ;;
  status) require_bundle; compose ps -a ;;
  destroy) destroy ;;
  *)
    printf 'Usage: bash scripts/college-demo.sh {pack [output.tar]|up|status|destroy}\n' >&2
    exit 2
    ;;
esac
