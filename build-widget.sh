#!/usr/bin/env bash
set -euo pipefail

readonly ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SRC_DIR="${ROOT_DIR}/kde/plasmoid"
readonly DEFAULT_OUT="${ROOT_DIR}/lenovo-conservation-mode-widget.plasmoid"

die() {
  echo "Error: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage:
  ./build-widget.sh [output-file.plasmoid]
EOF
}

main() {
  local out_file="${1:-${DEFAULT_OUT}}"
  [[ "${1:-}" != "-h" && "${1:-}" != "--help" ]] || { usage; exit 0; }

  [[ -d "${SRC_DIR}" ]] || die "plasmoid source missing: ${SRC_DIR}"
  command -v zip >/dev/null 2>&1 || die "'zip' command is required."

  local tmp_dir
  tmp_dir="$(mktemp -d)"
  trap "rm -rf '${tmp_dir}'" EXIT

  cp -a "${SRC_DIR}/." "${tmp_dir}/"
  rm -f "${out_file}"
  (cd "${tmp_dir}" && zip -qr "${out_file}" .)

  echo "Created widget package: ${out_file}"
}

main "$@"
