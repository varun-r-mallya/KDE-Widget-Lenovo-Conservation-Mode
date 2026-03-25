#!/usr/bin/env bash
set -euo pipefail

readonly DST_HELPER="/usr/local/libexec/lenovo-conservation-mode-helper"
readonly DST_WRAPPER="/usr/local/bin/lenovo-conservation-mode"
readonly DST_POLICY="/usr/share/polkit-1/actions/org.lenovo.conservationmode.policy"
readonly DST_RULE="/etc/polkit-1/rules.d/49-lenovo-conservation-mode.rules"

readonly LEGACY_DESKTOP_BASENAME="lenovo-conservation-mode-toggle.desktop"
readonly WIDGET_ID="org.lenovo.conservationmode"

die() {
  echo "Error: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage:
  sudo ./uninstall.sh --user <linux-username>
EOF
}

require_root() {
  [[ "${EUID}" -eq 0 ]] || die "run uninstaller as root (use sudo)."
}

parse_args() {
  TARGET_USER=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --user)
        shift
        TARGET_USER="${1:-}"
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
  [[ -n "${TARGET_USER}" ]] || die "--user is required."
  id -u "${TARGET_USER}" >/dev/null 2>&1 || die "user not found: ${TARGET_USER}"
}

remove_root_files() {
  rm -f "${DST_HELPER}" "${DST_WRAPPER}" "${DST_POLICY}" "${DST_RULE}"
}

remove_user_artifacts() {
  local user_home
  user_home="$(getent passwd "${TARGET_USER}" | cut -d: -f6)"
  [[ -n "${user_home}" ]] || die "unable to resolve home for user: ${TARGET_USER}"

  rm -f "${user_home}/.local/share/applications/${LEGACY_DESKTOP_BASENAME}"
  rm -rf "${user_home}/.local/share/plasma/plasmoids/${WIDGET_ID}"
}

main() {
  require_root
  parse_args "$@"
  remove_root_files
  remove_user_artifacts

  echo "Uninstalled root integration and local widget files for ${TARGET_USER}."
  echo "If widget is still visible, remove it from panel and run: kquitapp6 plasmashell && kstart6 plasmashell"
}

main "$@"
