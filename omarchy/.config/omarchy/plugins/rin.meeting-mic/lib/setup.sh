#!/usr/bin/env bash
# Install PipeWire filter config and verify DeepFilterNet LADSPA plugin.
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PIPEWIRE_DIR="${HOME}/.config/pipewire/pipewire.conf.d"
PIPEWIRE_CONF="${PIPEWIRE_DIR}/rin-meeting-mic.conf"
TEMPLATE="${PLUGIN_DIR}/config/pipewire-filter-chain.conf"
DOTFILES_CONF="${HOME}/dotfiles/omarchy/.config/pipewire/pipewire.conf.d/rin-meeting-mic.conf"
LEGACY_CONF="${HOME}/.config/pipewire/filter-chain.conf.d/rin-meeting-mic.conf"

mode="${1:---install}"

check_deps() {
  [[ -f /usr/lib/ladspa/libdeep_filter_ladspa.so ]]
}

install_pipewire() {
  mkdir -p "${PIPEWIRE_DIR}"
  if [[ -f "${DOTFILES_CONF}" ]]; then
    if [[ ! -e "${PIPEWIRE_CONF}" ]]; then
      ln -sf "${DOTFILES_CONF}" "${PIPEWIRE_CONF}"
    fi
  elif [[ ! -f "${PIPEWIRE_CONF}" ]]; then
    cp "${TEMPLATE}" "${PIPEWIRE_CONF}"
  fi
  if [[ -L "${LEGACY_CONF}" || -f "${LEGACY_CONF}" ]]; then
    rm -f "${LEGACY_CONF}"
  fi
}

reload_audio() {
  systemctl --user try-restart wireplumber pipewire pipewire-pulse 2>/dev/null || true
}

case "${mode}" in
  --check)
    check_deps && [[ -f "${PIPEWIRE_CONF}" ]]
    ;;
  --pipewire-only)
    install_pipewire
    ;;
  --install)
    if ! check_deps; then
      echo "rin.meeting-mic: install deepfilternet-plus-bin first" >&2
      echo "  omarchy pkg aur add deepfilternet-plus-bin" >&2
      notify-send -u normal "Meeting Mic" "DeepFilterNet fehlt. Installiere: omarchy pkg aur add deepfilternet-plus-bin"
      exit 1
    fi
    install_pipewire
    reload_audio
    sleep 0.8
    if pactl list sources short 2>/dev/null | awk '$2 == "rin_meeting_mic" { found=1 } END { exit found ? 0 : 1 }'; then
      notify-send -u low "Meeting Mic" "Setup ok. Virtual Mic: Rin Meeting Mic"
      echo "Setup ok: rin_meeting_mic sichtbar"
    else
      notify-send -u normal "Meeting Mic" "Setup fertig, aber Virtual Mic noch nicht sichtbar. PipeWire neu starten?"
      echo "Setup warnung: rin_meeting_mic nicht in pactl" >&2
      exit 2
    fi
    ;;
  *)
    echo "usage: setup.sh [--install|--check|--pipewire-only]" >&2
    exit 2
    ;;
esac
