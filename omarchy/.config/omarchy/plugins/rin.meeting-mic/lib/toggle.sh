#!/usr/bin/env bash
# Toggle meeting mode: default mic ↔ Rin Meeting Mic (DeepFilterNet).
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STATE_DIR="${HOME}/.local/share/rin-meeting-mic"
STATE_FILE="${STATE_DIR}/state.json"
FILTER_NODE="rin_meeting_mic"
FILTER_LABEL="Rin Meeting Mic"

mkdir -p "${STATE_DIR}"
if [[ ! -f "${STATE_FILE}" ]]; then
  printf '%s\n' '{"meeting_mode":false,"attenuation_db":24,"preset":"office","last_raw_id":null,"last_raw_name":null}' > "${STATE_FILE}"
fi

if ! "${PLUGIN_DIR}/lib/setup.sh" --check >/dev/null 2>&1; then
  notify-send -u normal "Meeting Mic" "Setup fehlt. Rechtsklick → Panel → Setup ausführen."
  exit 1
fi

status_json="$("${PLUGIN_DIR}/lib/status.sh")"
ready="$(jq -r '.ready' <<<"${status_json}")"
if [[ "${ready}" != "true" ]]; then
  notify-send -u normal "Meeting Mic" "Filter nicht bereit. Panel öffnen für Setup."
  exit 1
fi

meeting_mode="$(jq -r '.meeting_mode' <<<"${status_json}")"

source_name_for_id() {
  local id="$1"
  pactl list sources short 2>/dev/null | awk -v wanted="${id}" '$1 == wanted { print $2; exit }'
}

if [[ "${meeting_mode}" == "true" ]]; then
  restore_name="$(jq -r '.last_raw_name // empty' "${STATE_FILE}")"
  if [[ -z "${restore_name}" || "${restore_name}" == "null" ]]; then
    restore_id="$(jq -r '.last_raw_id // empty' "${STATE_FILE}")"
    if [[ -n "${restore_id}" && "${restore_id}" != "null" ]]; then
      restore_name="$(source_name_for_id "${restore_id}")"
    fi
  fi
  if [[ -n "${restore_name}" && "${restore_name}" != "${FILTER_NODE}" ]]; then
    pactl set-default-source "${restore_name}"
  fi
  jq '.meeting_mode = false' "${STATE_FILE}" > "${STATE_FILE}.tmp"
  mv "${STATE_FILE}.tmp" "${STATE_FILE}"
  notify-send -u low "Meeting Mic" "Aus — normales Mikrofon aktiv"
  exit 0
fi

current_default="$(pactl get-default-source 2>/dev/null || true)"
if [[ -n "${current_default}" && "${current_default}" != "${FILTER_NODE}" ]]; then
  current_id="$(pactl list sources short 2>/dev/null | awk -v n="${current_default}" '$2 == n { print $1; exit }')"
  jq --arg id "${current_id}" --arg name "${current_default}" \
    '.last_raw_id = $id | .last_raw_name = $name | .meeting_mode = true' "${STATE_FILE}" > "${STATE_FILE}.tmp"
  mv "${STATE_FILE}.tmp" "${STATE_FILE}"
fi

pactl set-default-source "${FILTER_NODE}"
notify-send -u low "Meeting Mic" "An — ${FILTER_LABEL} aktiv. In Meet/Teams dieses Mic wählen."
