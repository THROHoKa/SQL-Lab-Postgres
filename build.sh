#!/usr/bin/env bash
set -euo pipefail

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$root"
check_only=false
case "${*:-}" in
    '') ;;
    --check) check_only=true ;;
    *) echo 'Usage: bash ./build.sh [--check]' >&2; exit 2 ;;
esac
os=$(uname -s)
arch=$(uname -m)
docker=(docker)

die() { printf '%s\n' "$*" >&2; exit 1; }
as_admin() { if [[ $(id -u) == 0 ]]; then "$@"; else sudo "$@"; fi; }

install_desktop() (
    if command -v brew >/dev/null 2>&1; then
        brew install --cask docker-desktop
        exit
    fi
    local_arch=amd64
    [[ $arch != arm64 ]] || local_arch=arm64
    scratch=$(mktemp -d)
    mount="$scratch/Docker"
    mkdir "$mount"
    attached=false
    cleanup() {
        if $attached; then hdiutil detach "$mount" >/dev/null 2>&1 || return; fi
        rm -f -- "$scratch/Docker.dmg"
        rmdir -- "$mount" "$scratch"
    }
    trap cleanup EXIT
    curl -fsSL "https://desktop.docker.com/mac/main/$local_arch/Docker.dmg" -o "$scratch/Docker.dmg"
    hdiutil attach "$scratch/Docker.dmg" -mountpoint "$mount" -nobrowse -readonly
    attached=true
    as_admin "$mount/Docker.app/Contents/MacOS/install" --user="$(id -un)"
)

install_engine() (
    if ! command -v curl >/dev/null 2>&1; then
        if command -v apt-get >/dev/null 2>&1; then
            as_admin apt-get update && as_admin apt-get install -y curl
        elif command -v dnf >/dev/null 2>&1; then
            as_admin dnf install -y curl
        else
            die 'Install curl and follow the Docker Engine instructions for your Linux distribution.'
        fi
    fi
    installer=$(mktemp)
    trap 'rm -f -- "$installer"' EXIT
    curl -fsSL https://get.docker.com -o "$installer"
    as_admin sh "$installer"
)

case "$os" in
    Darwin)
        export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"
        if ! command -v docker >/dev/null 2>&1; then
            $check_only && die 'Docker Desktop is missing.'
            install_desktop
        fi
        ;;
    Linux)
        if grep -qi microsoft /proc/sys/kernel/osrelease &&
           ! docker info >/dev/null 2>&1; then
            die 'From Windows PowerShell, run .\build.ps1 to set up Docker Desktop and WSL 2.'
        fi
        if ! command -v docker >/dev/null 2>&1; then
            $check_only && die 'Docker Engine is missing.'
            if command -v pacman >/dev/null 2>&1; then
                as_admin pacman -S --needed docker docker-compose
            else
                install_engine
            fi
        fi
        if ! docker compose version >/dev/null 2>&1; then
            $check_only && die 'The Docker Compose plugin is missing.'
            if command -v apt-get >/dev/null 2>&1; then
                as_admin apt-get update
                as_admin apt-get install -y docker-compose-plugin || as_admin apt-get install -y docker-compose-v2
            elif command -v dnf >/dev/null 2>&1; then
                as_admin dnf install -y docker-compose-plugin
            elif command -v pacman >/dev/null 2>&1; then
                as_admin pacman -S --needed docker-compose
            else
                die 'Install the Compose plugin for your distribution: https://docs.docker.com/compose/install/linux/'
            fi
        fi
        ;;
    *) die "Unsupported host: $os. On Windows, use build.ps1." ;;
esac
docker compose version

endpoint=${DOCKER_HOST:-}
if [[ -z $endpoint ]]; then
    endpoint=$(docker context inspect --format '{{.Endpoints.docker.Host}}')
fi
[[ $endpoint == unix://* ]] || die 'Select a local Docker context before running the build.'

if ! docker info >/dev/null 2>&1; then
    $check_only && die 'The Docker engine is stopped or inaccessible.'
    if [[ $os == Darwin ]]; then
        open -a Docker
        printf 'Waiting for Docker Desktop. Complete any first-run prompts.\n'
        for ((attempt=0; attempt<60; attempt++)); do
            docker info >/dev/null 2>&1 && break
            sleep 2
        done
    else
        if ! as_admin docker info >/dev/null 2>&1; then
            as_admin systemctl start docker
        fi
        if ! docker info >/dev/null 2>&1; then docker=(sudo env "DOCKER_HOST=$endpoint" docker); fi
    fi
fi
[[ $("${docker[@]}" info --format '{{.OSType}}') == linux ]] || die 'Docker must be running Linux containers.'

if $check_only; then
    echo 'Docker and Compose are ready.'
    exit 0
fi

if [[ ! -e .env ]]; then
    if "${docker[@]}" volume inspect demo-databases-postgres_pg-data >/dev/null 2>&1; then
        die 'The PostgreSQL data volume already exists. Restore its original .env file before continuing.'
    fi
    password=$(od -An -v -tx1 -N24 /dev/urandom | tr -d '[:space:]')
    (umask 077; set -o noclobber; printf 'DEMO_SQL_PASSWORD=Db7_%s\n' "$password" > .env)
    unset password
fi

if ! grep -q '^QUIZ_DB_PASSWORD=.' .env; then
    quiz_password=$(od -An -v -tx1 -N24 /dev/urandom | tr -d '[:space:]')
    printf '\nQUIZ_DB_PASSWORD=Quiz7_%s\n' "$quiz_password" >> .env
    unset quiz_password
fi

compose=("${docker[@]}" compose --env-file "$root/.env" -f "$root/compose.yaml")
"${compose[@]}" config --quiet
"${compose[@]}" --profile setup pull postgres load-datasets dbgate
"${compose[@]}" build lab slides
"${compose[@]}" up -d --wait --wait-timeout 300 postgres
"${compose[@]}" run --rm --name demo-databases-postgres-loader load-datasets
"${compose[@]}" up -d --wait --wait-timeout 150 dbgate lab
"${compose[@]}" ps
printf 'Open the SQL Lab at http://%s\n' "$("${compose[@]}" port lab 8080)"
