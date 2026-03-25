#!/usr/bin/env bash
set -euo pipefail

readonly SYSFS_PATH="/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode"

usage() {
  cat <<'EOF'
Usage:
  lenovo-conservation-mode-helper.sh get
  lenovo-conservation-mode-helper.sh on
  lenovo-conservation-mode-helper.sh off
  lenovo-conservation-mode-helper.sh toggle
  lenovo-conservation-mode-helper.sh set <on|off>
EOF
}

die() {
  echo "Error: $*" >&2
  exit 1
}

require_root() {
  [[ "${EUID}" -eq 0 ]] || die "this helper must run as root."
}

assert_sysfs() {
  [[ -e "${SYSFS_PATH}" ]] || die "sysfs path not found: ${SYSFS_PATH}"
  [[ -r "${SYSFS_PATH}" ]] || die "cannot read: ${SYSFS_PATH}"
  [[ -w "${SYSFS_PATH}" ]] || die "cannot write: ${SYSFS_PATH}"
}

read_raw() {
  local value
  value="$(<"${SYSFS_PATH}")"
  value="${value//$'\n'/}"
  case "${value}" in
    0|1) ;;
    *) die "unexpected sysfs value: ${value}" ;;
  esac
  printf '%s\n' "${value}"
}

read_state() {
  local raw
  raw="$(read_raw)"
  if [[ "${raw}" == "1" ]]; then
    printf 'on\n'
  else
    printf 'off\n'
  fi
}

write_state() {
  local desired="${1:-}"
  local raw
  case "${desired}" in
    on) raw="1" ;;
    off) raw="0" ;;
    *) die "invalid state '${desired}', expected 'on' or 'off'." ;;
  esac

  printf '%s\n' "${raw}" > "${SYSFS_PATH}"
}

main() {
  local cmd="${1:-}"
  require_root
  assert_sysfs

  case "${cmd}" in
    get)
      read_state
      ;;
    on)
      write_state on
      read_state
      ;;
    off)
      write_state off
      read_state
      ;;
    toggle)
      if [[ "$(read_state)" == "on" ]]; then
        write_state off
      else
        write_state on
      fi
      read_state
      ;;
    set)
      shift || true
      write_state "${1:-}"
      read_state
      ;;
    *)
      usage
      exit 2
      ;;
  esac
}

main "$@"
