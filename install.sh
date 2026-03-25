#!/usr/bin/env bash
set -euo pipefail

readonly ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SRC_HELPER="${ROOT_DIR}/scripts/lenovo-conservation-mode-helper.sh"
readonly SRC_WRAPPER="${ROOT_DIR}/scripts/lenovo-conservation-mode"
readonly SRC_POLICY="${ROOT_DIR}/polkit/org.lenovo.conservationmode.policy"
readonly SRC_RULE_TEMPLATE="${ROOT_DIR}/polkit/49-lenovo-conservation-mode.rules.template"

readonly DST_HELPER="/usr/local/libexec/lenovo-conservation-mode-helper"
readonly DST_WRAPPER="/usr/local/bin/lenovo-conservation-mode"
readonly DST_POLICY="/usr/share/polkit-1/actions/org.lenovo.conservationmode.policy"
readonly DST_RULE="/etc/polkit-1/rules.d/49-lenovo-conservation-mode.rules"
readonly LEGACY_DESKTOP_BASENAME="lenovo-conservation-mode-toggle.desktop"
readonly WIDGET_ID="org.lenovo.conservationmode"

usage() {
  cat <<'EOF'
Usage:
  sudo ./install.sh --user <linux-username>

Notes:
  --user         user allowed to run conservation mode helper without password.
EOF
}

die() {
  echo "Error: $*" >&2
  exit 1
}

require_root() {
  [[ "${EUID}" -eq 0 ]] || die "run installer as root (use sudo)."
}

parse_args() {
  ALLOWED_USER=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user)
        shift
        ALLOWED_USER="${1:-}"
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        die "unknown argument: $1"
        ;;
    esac
    shift || true
  done

  [[ -n "${ALLOWED_USER}" ]] || die "--user is required."
  id -u "${ALLOWED_USER}" >/dev/null 2>&1 || die "user not found: ${ALLOWED_USER}"
}

install_scripts() {
  install -D -m 0755 "${SRC_HELPER}" "${DST_HELPER}"
  install -D -m 0755 "${SRC_WRAPPER}" "${DST_WRAPPER}"
}

install_polkit() {
  install -D -m 0644 "${SRC_POLICY}" "${DST_POLICY}"
  sed "s/__USERNAME__/${ALLOWED_USER}/g" "${SRC_RULE_TEMPLATE}" > "${DST_RULE}"
  chmod 0644 "${DST_RULE}"
}

cleanup_legacy_launcher() {
  local user_home
  user_home="$(getent passwd "${ALLOWED_USER}" | cut -d: -f6)"
  [[ -n "${user_home}" ]] || die "unable to resolve home for user: ${ALLOWED_USER}"

  local legacy_desktop="${user_home}/.local/share/applications/${LEGACY_DESKTOP_BASENAME}"
  rm -f "${legacy_desktop}"
  rm -rf "${user_home}/.local/share/plasma/plasmoids/${WIDGET_ID}"
}

main() {
  require_root
  parse_args "$@"
  install_scripts
  install_polkit
  cleanup_legacy_launcher

  echo "Installed."
  echo "Allowed user: ${ALLOWED_USER}"
  echo "You can now run: lenovo-conservation-mode status"
  echo "Then package widget file with: ./build-widget.sh"
}

main "$@"
