#!/usr/bin/env bash
# JSON status for rin.meeting-mic widget.
set -euo pipefail

STATE_DIR="${HOME}/.local/share/rin-meeting-mic"
STATE_FILE="${STATE_DIR}/state.json"
FILTER_NODE="rin_meeting_mic"
FILTER_LABEL="Rin Meeting Mic"
PIPEWIRE_CONF="${HOME}/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf"

mkdir -p "${STATE_DIR}"
if [[ ! -f "${STATE_FILE}" ]]; then
  printf '%s\n' '{"meeting_mode":false,"attenuation_db":24,"preset":"office","last_raw_id":null}' > "${STATE_FILE}"
fi

filter_installed=false
[[ -f /usr/lib/ladspa/libdeep_filter_ladspa.so ]] && filter_installed=true

filter_configured=false
[[ -f "${PIPEWIRE_CONF}" ]] && filter_configured=true

filtered_id=""
filtered_name=""
filtered_visible=false
default_id=""
default_name=""

while IFS=$'\t' read -r idx name _rest; do
  [[ -z "${idx}" ]] && continue
  if [[ "${name}" == "${FILTER_NODE}" ]]; then
    filtered_id="${idx}"
    filtered_name="${FILTER_LABEL}"
    filtered_visible=true
  fi
done < <(pactl list sources short 2>/dev/null || true)

default_name_raw="$(pactl get-default-source 2>/dev/null || true)"
if [[ -n "${default_name_raw}" ]]; then
  default_id="$(pactl list sources short 2>/dev/null | awk -v n="${default_name_raw}" '$2 == n { print $1; exit }')"
  default_name="$(wpctl inspect "${default_id}" 2>/dev/null | awk -F' = ' '/node.description/ {gsub(/"/, "", $2); print $2; exit}' || true)"
  if [[ -z "${default_name}" ]]; then
    default_name="${default_name_raw}"
  fi
fi

meeting_mode=false
if [[ -n "${default_id}" && -n "${filtered_id}" && "${default_id}" == "${filtered_id}" ]]; then
  meeting_mode=true
fi

attenuation_db="$(jq -r '.attenuation_db // 24' "${STATE_FILE}")"
preset="$(jq -r '.preset // "office"' "${STATE_FILE}")"

ready=false
if [[ "${filter_installed}" == true && "${filter_configured}" == true && "${filtered_visible}" == true ]]; then
  ready=true
fi

jq -n \
  --argjson filter_installed "${filter_installed}" \
  --argjson filter_configured "${filter_configured}" \
  --argjson filtered_visible "${filtered_visible}" \
  --argjson meeting_mode "${meeting_mode}" \
  --argjson ready "${ready}" \
  --argjson attenuation_db "${attenuation_db}" \
  --arg preset "${preset}" \
  --arg default_id "${default_id}" \
  --arg default_name "${default_name}" \
  --arg filtered_id "${filtered_id}" \
  --arg filtered_name "${filtered_name}" \
  '{
    filter_installed: $filter_installed,
    filter_configured: $filter_configured,
    filtered_visible: $filtered_visible,
    meeting_mode: $meeting_mode,
    ready: $ready,
    attenuation_db: $attenuation_db,
    preset: $preset,
    default_id: $default_id,
    default_name: $default_name,
    filtered_id: $filtered_id,
    filtered_name: $filtered_name,
    meet_hint: "Google Meet / Teams → Mikrofon: Rin Meeting Mic"
  }'
