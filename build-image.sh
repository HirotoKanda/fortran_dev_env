#!/usr/bin/env bash
set -euo pipefail

image_name="fortran-dev-ubuntu"
username="Hiroto"
uid_value="1001"
gid_value="1001"

usage() {
  cat <<'EOF'
Usage: ./build-image.sh [options]

Options:
  -t, --tag NAME         Image tag to build. Default: fortran-dev-ubuntu
  -u, --username NAME    Container username. Default: Hiroto
      --uid UID          Container user id. Default: 1001
      --gid GID          Container group id. Default: 1001
  -h, --help             Show this help text

Examples:
  ./build-image.sh
  ./build-image.sh --username developer
  ./build-image.sh --username developer --uid 1000 --gid 1000
  ./build-image.sh --tag fortran-dev-alice --username alice
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--tag)
      image_name="${2:?missing value for $1}"
      shift 2
      ;;
    -u|--username)
      username="${2:?missing value for $1}"
      shift 2
      ;;
    --uid)
      uid_value="${2:?missing value for $1}"
      shift 2
      ;;
    --gid)
      gid_value="${2:?missing value for $1}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "${username}" ]]; then
  echo "Username must not be empty." >&2
  exit 1
fi

docker build \
  --build-arg "USERNAME=${username}" \
  --build-arg "USER_UID=${uid_value}" \
  --build-arg "USER_GID=${gid_value}" \
  -t "${image_name}" \
  .
