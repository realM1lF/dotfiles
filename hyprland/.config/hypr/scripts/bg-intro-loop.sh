#!/bin/bash
# Intro + endless loop for a background.
#
# Omarchy plays a background intro (<dir>/intros/<stem>.mp4) only over a still
# background, and owe rejects intros while a video background plays. Layout:
#   <dir>/<stem>.jpg              still = first frame of the loop (picker entry)
#   <dir>/intros/<stem>.mp4       intro, played by Omarchy at login
#   <dir>/loops/<stem>.mp4        endless loop, hidden from the picker
# Runs at login: points the background at the still so Omarchy plays the intro,
# waits for the intro to end, then hands over to the loop. The intro ends on the
# still, which is the loop's first frame, so the switch is invisible.
# Works whether the background currently points at the still or at the loop.
set -euo pipefail

state="$HOME/.local/state/omarchy"
link="$state/current/background"
cur=$(readlink -f "$link" 2>/dev/null) || exit 0
stem=${cur##*/}
stem=${stem%.*}

still="" loop=""
if [[ ${cur%/*} == */loops ]]; then
  loop=$cur
  dir=${cur%/loops/*}
  for ext in jpg jpeg png webp; do
    [[ -f $dir/$stem.$ext ]] && { still="$dir/$stem.$ext"; break; }
  done
elif [[ ${cur,,} =~ \.(jpg|jpeg|png|webp)$ ]]; then
  still=$cur
  for ext in mp4 webm mkv mov; do
    [[ -f ${cur%/*}/loops/$stem.$ext ]] && { loop="${cur%/*}/loops/$stem.$ext"; break; }
  done
fi
[[ -n $still && -n $loop ]] || exit 0

owe_status() { timeout 1 owe status 2>/dev/null || true; }

intro_on=true
[[ -f $state/toggles/background-intros-off ]] && intro_on=false
[[ $(hyprctl -j getoption animations:enabled 2>/dev/null | jq -r '.bool') == "false" ]] && intro_on=false
[[ -n $(omarchy-theme-bg-boot-intro --resolve-only "$still" 2>/dev/null) ]] || intro_on=false

if $intro_on; then
  # Before the shell looks for its login intro, so it finds the still's intro.
  ln -nsf "$still" "$link"
  for _ in $(seq 100); do   # wallpaper engine starts with the shell
    [[ -n $(owe_status) ]] && break
    sleep 0.2
  done
  started=false
  for _ in $(seq 40); do    # up to 8 s for the intro to start
    [[ $(owe_status | jq -r '.intro') == "true" ]] && { started=true; break; }
    sleep 0.2
  done
  if $started; then
    for _ in $(seq 150); do # up to 30 s for it to end
      [[ $(owe_status | jq -r '.intro') == "true" ]] || break
      sleep 0.2
    done
  fi
  # The user picked another background meanwhile: leave it alone.
  [[ $(readlink -f "$link") == "$still" ]] || exit 0
fi

omarchy-theme-bg-set "$loop"
