#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DEST_PLIST="${HOME}/Library/LaunchAgents/com.glados.autocheckin.plist"
INSTALL_DIR="${HOME}/Library/Application Support/glados-autocheckin"
SCRIPT_PATH="${INSTALL_DIR}/glados_autocheckin.sh"
LOG_PATH="${HOME}/Library/Logs/glados-autocheckin/launchd.log"

mkdir -p "${HOME}/Library/LaunchAgents" "${HOME}/Library/Logs/glados-autocheckin" "${INSTALL_DIR}"

install -m 755 "${REPO_ROOT}/scripts/glados_autocheckin.sh" "${SCRIPT_PATH}"

cat > "${DEST_PLIST}" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.glados.autocheckin</string>
  <key>ProgramArguments</key>
  <array>
    <string>${SCRIPT_PATH}</string>
    <string>run</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>LimitLoadToSessionType</key>
  <string>Aqua</string>
  <key>StandardOutPath</key>
  <string>${LOG_PATH}</string>
  <key>StandardErrorPath</key>
  <string>${LOG_PATH}</string>
  <key>KeepAlive</key>
  <false/>
</dict>
</plist>
EOF

chmod 644 "${DEST_PLIST}"

if launchctl print "gui/${UID}/com.glados.autocheckin" >/dev/null 2>&1; then
  launchctl bootout "gui/${UID}" "${DEST_PLIST}" >/dev/null 2>&1 || true
fi

launchctl bootstrap "gui/${UID}" "${DEST_PLIST}"
launchctl enable "gui/${UID}/com.glados.autocheckin"

printf '%s\n' "Installed script: ${SCRIPT_PATH}"
printf '%s\n' "Installed LaunchAgent: ${DEST_PLIST}"
printf '%s\n' "Log file: ${LOG_PATH}"
