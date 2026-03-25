#!/usr/bin/env bash
set -euo pipefail

readonly ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SRC_HELPER="${ROOT_DIR}/scripts/lenovo-conservation-mode-helper.sh"
readonly SRC_WRAPPER="${ROOT_DIR}/scripts/lenovo-conservation-mode"
readonly SRC_POLICY="${ROOT_DIR}/polkit/org.lenovo.conservationmode.policy"
readonly SRC_RULE_TEMPLATE="${ROOT_DIR}/polkit/49-lenovo-conservation-mode.rules.template"
readonly SRC_DESKTOP="${ROOT_DIR}/kde/lenovo-conservation-mode-toggle.desktop"

readonly DST_HELPER="/usr/local/libexec/lenovo-conservation-mode-helper"
readonly DST_WRAPPER="/usr/local/bin/lenovo-conservation-mode"
readonly DST_POLICY="/usr/share/polkit-1/actions/org.lenovo.conservationmode.policy"
readonly DST_RULE="/etc/polkit-1/rules.d/49-lenovo-conservation-mode.rules"

usage() {
  cat <<'EOF'
Usage:
  sudo ./install.sh --user <linux-username> [--desktop-user <linux-username>]

Notes:
  --user         user allowed to run conservation mode helper without password.
  --desktop-user user whose desktop launcher will be installed.
                 defaults to --user value.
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
  DESKTOP_USER=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user)
        shift
        ALLOWED_USER="${1:-}"
        ;;
      --desktop-user)
        shift
        DESKTOP_USER="${1:-}"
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

  if [[ -z "${DESKTOP_USER}" ]]; then
    DESKTOP_USER="${ALLOWED_USER}"
  fi
  id -u "${DESKTOP_USER}" >/dev/null 2>&1 || die "desktop user not found: ${DESKTOP_USER}"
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

install_desktop_launcher() {
  local user_home
  user_home="$(getent passwd "${DESKTOP_USER}" | cut -d: -f6)"
  [[ -n "${user_home}" ]] || die "unable to resolve home for user: ${DESKTOP_USER}"

  local target_dir="${user_home}/.local/share/applications"
  local target_file="${target_dir}/lenovo-conservation-mode-toggle.desktop"
  install -d -m 0755 "${target_dir}"
  install -m 0644 "${SRC_DESKTOP}" "${target_file}"
  chown "${DESKTOP_USER}:${DESKTOP_USER}" "${target_file}"
}

main() {
  require_root
  parse_args "$@"
  install_scripts
  install_polkit
  install_desktop_launcher

  echo "Installed."
  echo "Allowed user: ${ALLOWED_USER}"
  echo "Desktop launcher user: ${DESKTOP_USER}"
  echo "You can now run: lenovo-conservation-mode status"
}

main "$@"
