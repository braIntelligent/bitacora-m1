#!/usr/bin/env bash
# Oculta/muestra la barra. Al ocultarla quita el espacio reservado en yabai
# (external_bar) para que las ventanas lo ocupen; al mostrarla lo devuelve.
SB="$HOME/.local/bin/sketchybar"
YB="$HOME/.local/bin/yabai"
BAR_SPACE=36

state=$("$SB" --query bar 2>/dev/null | grep '"hidden"' | grep -oE 'on|off' | head -1)

if [ "$state" = "on" ]; then
  "$SB" --bar hidden=off
  "$YB" -m config external_bar all:$BAR_SPACE:0
else
  "$SB" --bar hidden=on
  "$YB" -m config external_bar off:0:0
fi
