#!/usr/bin/env bash
# Apply noise-reduction preset (rewrites PipeWire config + reloads audio stack).
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STATE_DIR="${HOME}/.local/share/rin-meeting-mic"
STATE_FILE="${STATE_DIR}/state.json"
PIPEWIRE_CONF="${HOME}/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf"
TEMPLATE="${PLUGIN_DIR}/config/pipewire-filter-chain.conf"

preset="${1:-}"
case "${preset}" in
  light) db=12; label="light" ;;
  office) db=24; label="office" ;;
  strong) db=36; label="strong" ;;
  *)
    echo "usage: set-preset.sh light|office|strong" >&2
    exit 2
    ;;
esac

mkdir -p "${STATE_DIR}" "$(dirname "${PIPEWIRE_CONF}")"
"${PLUGIN_DIR}/lib/setup.sh" --pipewire-only

if [[ ! -f "${PIPEWIRE_CONF}" ]]; then
  cp "${TEMPLATE}" "${PIPEWIRE_CONF}"
fi

sed -i -E "s/\"Attenuation Limit \\(dB\\)\" [0-9]+/\"Attenuation Limit (dB)\" ${db}/" "${PIPEWIRE_CONF}"

jq --arg preset "${label}" --argjson db "${db}" \
  '.preset = $preset | .attenuation_db = $db' "${STATE_FILE}" > "${STATE_FILE}.tmp"
mv "${STATE_FILE}.tmp" "${STATE_FILE}"

systemctl --user try-restart wireplumber pipewire pipewire-pulse 2>/dev/null || true
sleep 0.8
notify-send -u low "Meeting Mic" "Preset ${label} (${db} dB). Filter neu geladen."
