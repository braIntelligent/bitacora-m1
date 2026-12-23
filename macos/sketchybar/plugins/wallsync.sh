#!/usr/bin/env bash
# Mantiene el mismo fondo en todos los Spaces y pantallas. AppleScript solo cambia el
# fondo del Space visible, así que:
#   - space_change: si el Space al que llegaste tiene otro fondo, le pone el actual
#   - display_change: al conectar/desconectar una pantalla (iPad Sidecar, monitor)
#     reaplica el fondo; macOS le pone el último que recordaba para ella
w=$(cat "$HOME/.cache/wall" 2>/dev/null)
[ -f "$w" ] || exit 0
case "$SENDER" in
  space_change)
    actual=$(osascript -e 'tell application "System Events" to get picture of every desktop' 2>/dev/null)
    [ "$actual" = "$w" ] && exit 0 ;;
  display_change) sleep 2 ;;   # esperar a que la pantalla termine de montarse
  *) exit 0 ;;
esac
osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$w\"" >/dev/null 2>&1
