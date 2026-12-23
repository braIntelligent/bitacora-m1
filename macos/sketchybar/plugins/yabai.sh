#!/usr/bin/env bash
# Space como dot: focused=YELLOW lleno, ocupado=OCCUPIED lleno, vacio=DIM hueco.
source "$HOME/.config/sketchybar/colors.sh" 2>/dev/null
: "${YELLOW:=0xffe0af68}" "${OCCUPIED:=0xffbb9af7}" "${DIM:=0xff565f89}"
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"

SID="$1"
FOCUSED=$(yabai -m query --spaces --space 2>/dev/null | jq -r '.index')
COUNT=$(yabai -m query --windows --space "$SID" 2>/dev/null \
  | jq '[.[] | select(."is-minimized" == false and ."is-hidden" == false)] | length')

FILLED=$(printf '\xef\x84\x91')   # nf  circulo lleno (U+F111)
EMPTY=$(printf '\xef\x84\x8c')    # nf  circulo hueco (U+F10C)

if [ "$SID" = "$FOCUSED" ]; then
  sketchybar --set "$NAME" label="$FILLED" label.color=$YELLOW
elif [ "${COUNT:-0}" -gt 0 ]; then
  sketchybar --set "$NAME" label="$FILLED" label.color=$OCCUPIED
else
  sketchybar --set "$NAME" label="$EMPTY" label.color=$DIM
fi
