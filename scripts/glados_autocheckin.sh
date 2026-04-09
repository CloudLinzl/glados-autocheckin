#!/usr/bin/env bash

set -euo pipefail

APP_LABEL="com.glados.autocheckin"
DEFAULT_BASE_URL="${GLADOS_BASE_URL:-https://glados.cloud}"
CHECKIN_URL="${GLADOS_CHECKIN_URL:-${DEFAULT_BASE_URL}/console/checkin}"
STATE_DIR="${GLADOS_STATE_DIR:-${HOME}/Library/Application Support/glados-autocheckin}"
LOG_DIR="${GLADOS_LOG_DIR:-${HOME}/Library/Logs/glados-autocheckin}"
LAST_OPEN_DATE_FILE="${STATE_DIR}/last_open_date"

mkdir -p "${STATE_DIR}" "${LOG_DIR}"
umask 077

TODAY="$(date +%F)"
LOG_FILE="${LOG_DIR}/${TODAY}.log"

log() {
  local line
  line="$(printf '%s %s\n' "$(date '+%F %T')" "$*")"
  printf '%s\n' "${line}"
  printf '%s\n' "${line}" >> "${LOG_FILE}"
}

fail() {
  local line
  line="$(printf '%s %s\n' "$(date '+%F %T')" "ERROR: $*")"
  printf '%s\n' "${line}"
  printf '%s\n' "${line}" >> "${LOG_FILE}"
  exit 1
}

browser_available() {
  if osascript -e 'id of application "Safari"' >/dev/null 2>&1; then
    printf '%s\n' "Safari"
    return 0
  fi
  if osascript -e 'id of application "Google Chrome"' >/dev/null 2>&1; then
    printf '%s\n' "Google Chrome"
    return 0
  fi
  return 1
}

last_opened_today() {
  [[ -f "${LAST_OPEN_DATE_FILE}" ]] && [[ "$(cat "${LAST_OPEN_DATE_FILE}")" == "${TODAY}" ]]
}

mark_opened_today() {
  printf '%s\n' "${TODAY}" > "${LAST_OPEN_DATE_FILE}"
}

open_glados() {
  local browser="$1"
  log "Opening ${CHECKIN_URL} in ${browser}."
  open -g -a "${browser}" "${CHECKIN_URL}" >/dev/null 2>&1 || true
}

run_flow() {
  local browser

  if last_opened_today; then
    log "Already opened today (${TODAY}); skipping repeated browser launch."
    printf '%s\n' "already-opened"
    return 0
  fi

  browser="$(browser_available)" || fail "Neither Safari nor Google Chrome is available."
  open_glados "${browser}"
  mark_opened_today
  log "Opened GLaDOS page and marked today as handled."
  printf '%s\n' "opened"
}

main() {
  log "Starting ${APP_LABEL} with command: ${1:-run}"
  log "Using log file: ${LOG_FILE}"

  case "${1:-run}" in
    run|bootstrap)
      run_flow
      ;;
    dry-run)
      log "State dir: ${STATE_DIR}"
      log "Log file: ${LOG_FILE}"
      log "Target URL: ${CHECKIN_URL}"
      if browser_available >/dev/null; then
        log "Browser available."
      else
        log "No supported browser detected."
        return 1
      fi
      if last_opened_today; then
        log "Today is already marked as opened."
      else
        log "No successful open recorded for today."
      fi
      ;;
    *)
      printf 'Usage: %s {run|bootstrap|dry-run}\n' "$0" >&2
      exit 2
      ;;
  esac
}

main "$@"
