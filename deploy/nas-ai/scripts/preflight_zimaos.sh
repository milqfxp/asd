#!/usr/bin/env bash
set -euo pipefail

err() { echo "[ERROR] $*" >&2; }
info() { echo "[INFO]  $*"; }

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    err "Brak komendy: $1"
    return 1
  fi
}

main() {
  info "Preflight NAS AI dla ZimaOS"

  require_cmd docker
  if docker compose version >/dev/null 2>&1; then
    info "docker compose: OK"
  else
    err "Brak pluginu docker compose"
    exit 1
  fi

  if command -v nvidia-smi >/dev/null 2>&1; then
    info "nvidia-smi: OK"
    nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv,noheader || true
  else
    err "Brak nvidia-smi (GPU może nie być gotowe do Frigate)"
  fi

  info "Test dockera"
  docker info >/dev/null

  info "Walidacja compose"
  if ! docker compose --env-file .env.example -f docker-compose.yml config >/dev/null; then
    err "Walidacja compose nie przeszła. Sprawdź format 'gpus' w usłudze frigate (powinno być: gpus: [all])."
    exit 1
  fi

  info "Preflight zakończony."
}

main "$@"
