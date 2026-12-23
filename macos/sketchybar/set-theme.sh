#!/usr/bin/env bash
# Aplica un tema (de ~/.config/sketchybar/themes) a kitty, sketchybar, nvim y bordes.
# uso: set-theme.sh <id>     (cualquier archivo de themes/, sin el .sh)
theme="$1"
tdir="$HOME/.config/sketchybar/themes"
[ -f "$tdir/$theme.sh" ] || { echo "no existe el tema: $theme"; exit 1; }
. "$tdir/$theme.sh"
accent=${accent:-$blue}
dim=${dim:-$bg_alt}

h(){ printf '0xff%s' "${1#\#}"; }          # #rrggbb -> 0xffrrggbb
bgx="0xcc${bg#\#}"                          # bg translucido (frosted: se difumina con blur_radius)

# --- kitty: theme.conf (lo incluye ~/.config/kitty/kitty.conf) ---
cat > "$HOME/.config/kitty/theme.conf" <<EOT
# Colores del tema activo (set-theme.sh). No editar a mano.
foreground $fg
background $bg
color0 $black
color8 $black
color1 $red
color9 $red
color2 $green
color10 $green
color3 $yellow
color11 $yellow
color4 $blue
color12 $blue
color5 $magenta
color13 $magenta
color6 $cyan
color14 $cyan
color7 $white
color15 $white
cursor $white
cursor_text_color $bg
selection_foreground $fg
selection_background $bg_alt
EOT

# --- sketchybar: colors.sh ---
cat > "$HOME/.config/sketchybar/colors.sh" <<EOT
# Colores del tema activo ($name). Lo reescribe set-theme.sh.
export BAR_BG=$bgx
export FG=$(h "$fg")
export DIM=$(h "$dim")
export ACCENT=$(h "$accent")
export OCCUPIED=$(h "$magenta")
export GREEN=$(h "$green")
export RED=$(h "$red")
export YELLOW=$(h "$yellow")
export BLUE=$(h "$blue")
export BORDER=$(h "$bg_alt")
EOT


# --- neovim ---
# El fondo queda en NONE: se ve el de la terminal, que ya es el del tema.
mkdir -p "$HOME/.config/nvim/colors"
cat > "$HOME/.config/nvim/colors/tema.lua" <<EOT
-- Colores del tema activo. Lo reescribe set-theme.sh
vim.cmd("highlight clear")
vim.g.colors_name = "tema"
local c = {
    bg = "$bg", bg_alt = "$bg_alt", fg = "$fg", dim = "$dim", accent = "$accent",
    black = "$black", red = "$red", green = "$green", yellow = "$yellow",
    blue = "$blue", magenta = "$magenta", cyan = "$cyan",
}
local function hl(grupo, opciones) vim.api.nvim_set_hl(0, grupo, opciones) end

hl("Normal",       { fg = c.fg })
hl("NormalNC",     { fg = c.fg })
hl("NormalFloat",  { fg = c.fg, bg = c.bg_alt })
hl("FloatBorder",  { fg = c.accent, bg = c.bg_alt })
hl("SignColumn",   {})
hl("EndOfBuffer",  { fg = c.bg_alt })
hl("LineNr",       { fg = c.dim })
hl("CursorLineNr", { fg = c.accent, bold = true })
hl("CursorLine",   { bg = c.bg_alt })
hl("ColorColumn",  { bg = c.bg_alt })
hl("Visual",       { bg = c.black })
hl("Search",       { fg = c.bg, bg = c.yellow })
hl("IncSearch",    { fg = c.bg, bg = c.accent })
hl("CurSearch",    { fg = c.bg, bg = c.accent })
hl("MatchParen",   { fg = c.accent, bold = true, underline = true })
hl("NonText",      { fg = c.dim })
hl("Whitespace",   { fg = c.black })
hl("Folded",       { fg = c.dim, bg = c.bg_alt })
hl("WinSeparator", { fg = c.black })
hl("Pmenu",        { fg = c.fg, bg = c.bg_alt })
hl("PmenuSel",     { fg = c.bg, bg = c.accent })
hl("PmenuSbar",    { bg = c.bg_alt })
hl("PmenuThumb",   { bg = c.dim })
hl("StatusLine",     { fg = c.fg, bg = c.bg_alt })
hl("StatusLineNC",   { fg = c.dim, bg = c.bg_alt })
hl("StatusLineModo", { fg = c.bg, bg = c.accent, bold = true })
hl("TabLine",      { fg = c.dim, bg = c.bg_alt })
hl("TabLineSel",   { fg = c.bg, bg = c.accent })
hl("TabLineFill",  { bg = c.bg_alt })
hl("Title",        { fg = c.accent, bold = true })
hl("Directory",    { fg = c.blue })
hl("Question",     { fg = c.green })
hl("MoreMsg",      { fg = c.green })
hl("ModeMsg",      { fg = c.fg, bold = true })
hl("WarningMsg",   { fg = c.yellow })
hl("ErrorMsg",     { fg = c.red })

hl("Comment",    { fg = c.dim, italic = true })
hl("Constant",   { fg = c.yellow })
hl("String",     { fg = c.green })
hl("Character",  { fg = c.green })
hl("Number",     { fg = c.yellow })
hl("Boolean",    { fg = c.yellow })
hl("Identifier", { fg = c.fg })
hl("Function",   { fg = c.blue })
hl("Statement",  { fg = c.magenta })
hl("Keyword",    { fg = c.magenta })
hl("Operator",   { fg = c.cyan })
hl("PreProc",    { fg = c.magenta })
hl("Type",       { fg = c.cyan })
hl("Special",    { fg = c.cyan })
hl("Delimiter",  { fg = c.fg })
hl("Underlined", { fg = c.blue, underline = true })
hl("Todo",       { fg = c.bg, bg = c.yellow, bold = true })
hl("Error",      { fg = c.red })
-- Treesitter: capturas finas para distinguir mas que la sintaxis nativa.
hl("@variable",              { fg = c.fg })
hl("@variable.parameter",    { fg = c.yellow })                 -- parametros de funcion
hl("@variable.member",       { fg = c.cyan })                   -- campos/atributos (obj.campo)
hl("@variable.builtin",      { fg = c.red, italic = true })     -- self / this / cls
hl("@property",              { fg = c.cyan })
hl("@field",                 { fg = c.cyan })
hl("@function",              { fg = c.blue })
hl("@function.call",         { fg = c.blue })
hl("@function.method",       { fg = c.blue })
hl("@function.method.call",  { fg = c.blue })
hl("@function.builtin",      { fg = c.cyan })                   -- print / len / range
hl("@constructor",           { fg = c.cyan })
hl("@type",                  { fg = c.cyan })
hl("@type.builtin",          { fg = c.cyan, italic = true })    -- int / str / bool
hl("@constant",              { fg = c.yellow })
hl("@constant.builtin",      { fg = c.yellow, bold = true })    -- True / False / None
hl("@module",                { fg = c.yellow })                 -- nombres de modulo (import os)
hl("@namespace",             { fg = c.yellow })
hl("@attribute",             { fg = c.yellow })                 -- decoradores (@app.route)
hl("@keyword",               { fg = c.magenta })
hl("@keyword.function",      { fg = c.magenta })                -- def / function
hl("@keyword.return",        { fg = c.magenta })
hl("@keyword.import",        { fg = c.magenta })                -- import / from
hl("@keyword.operator",      { fg = c.magenta })                -- and / or / not / in
hl("@operator",              { fg = c.cyan })
hl("@string",                { fg = c.green })
hl("@string.escape",         { fg = c.cyan })                   -- \n \t
hl("@string.special",        { fg = c.cyan })
hl("@punctuation.bracket",   { fg = c.fg })
hl("@punctuation.delimiter", { fg = c.dim })                    -- , ; : (sutil)
hl("@punctuation.special",   { fg = c.cyan })                   -- {} dentro de f-strings
hl("@tag",                   { fg = c.magenta })
hl("@tag.attribute",         { fg = c.yellow })
hl("@tag.delimiter",         { fg = c.dim })

hl("DiagnosticError", { fg = c.red })
hl("DiagnosticWarn",  { fg = c.yellow })
hl("DiagnosticInfo",  { fg = c.blue })
hl("DiagnosticHint",  { fg = c.cyan })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.red })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.yellow })
hl("DiffAdd",    { fg = c.green })
hl("DiffChange", { fg = c.yellow })
hl("DiffDelete", { fg = c.red })
hl("DiffText",   { fg = c.bg, bg = c.yellow })
hl("Added",      { fg = c.green })
hl("Changed",    { fg = c.yellow })
hl("Removed",    { fg = c.red })
EOT

# --- herdr: bloque de tema al final de config.toml (el resto del archivo no se toca) ---
HERDR_CFG="$HOME/.config/herdr/config.toml"
if [ -f "$HERDR_CFG" ]; then
    case "$theme" in
        tokyonight) base="tokyo-night" ;;
        gruvbox|catppuccin) base="$theme" ;;
        *) base="terminal" ;;
    esac
    tmp=$(mktemp)
    awk '/^# >>> tema \(set-theme.sh\)/{skip=1} !skip{print} /^# <<< tema/{skip=0}' "$HERDR_CFG" > "$tmp"
    cat >> "$tmp" <<EOT
# >>> tema (set-theme.sh) — lo reescribe set-theme.sh, no editar a mano
[theme]
name = "$base"

[theme.custom]
accent = "$accent"
panel_bg = "reset"
sidebar_bg = "reset"
active_row_bg = "$bg_alt"
selection_bg = "$black"
surface0 = "$bg_alt"
surface1 = "$black"
surface_dim = "$bg_alt"
overlay0 = "$dim"
overlay1 = "$dim"
text = "$fg"
subtext0 = "$dim"
red = "$red"
green = "$green"
yellow = "$yellow"
blue = "$blue"
mauve = "$magenta"
teal = "$cyan"
peach = "$yellow"
# <<< tema
EOT
    mv "$tmp" "$HERDR_CFG"
    # una config por sesión (con su etiqueta), recargando las que estén corriendo
    "$HOME/.config/sketchybar/herdr-sesiones.sh"
fi

# --- glow: estilo glamour con la paleta del tema ---
# glow.yml (~/Library/Preferences/glow/) apunta a este JSON; cada glow nuevo lo lee al arrancar.
mkdir -p "$HOME/.config/glow"
cat > "$HOME/.config/glow/tema.json" <<EOT
{
  "document": { "block_prefix": "\n", "block_suffix": "\n", "color": "$fg", "margin": 2 },
  "block_quote": { "indent": 1, "indent_token": "│ ", "color": "$dim", "italic": true },
  "paragraph": {},
  "list": { "level_indent": 2 },
  "heading": { "block_suffix": "\n", "color": "$accent", "bold": true },
  "h1": { "prefix": " ", "suffix": " ", "color": "$bg", "background_color": "$accent", "bold": true },
  "h2": { "prefix": "## " },
  "h3": { "prefix": "### " },
  "h4": { "prefix": "#### ", "color": "$magenta" },
  "h5": { "prefix": "##### ", "color": "$magenta" },
  "h6": { "prefix": "###### ", "color": "$magenta", "bold": false },
  "text": {},
  "strikethrough": { "crossed_out": true },
  "emph": { "italic": true },
  "strong": { "bold": true, "color": "$yellow" },
  "hr": { "color": "$dim", "format": "\n────────────────────\n" },
  "item": { "block_prefix": "• " },
  "enumeration": { "block_prefix": ". " },
  "task": { "ticked": "[✓] ", "unticked": "[ ] " },
  "link": { "color": "$cyan", "underline": true },
  "link_text": { "color": "$cyan", "bold": true },
  "image": { "color": "$magenta", "underline": true },
  "image_text": { "color": "$dim", "format": "Imagen: {{.text}} →" },
  "code": { "prefix": " ", "suffix": " ", "color": "$green", "background_color": "$bg_alt" },
  "code_block": {
    "color": "$fg",
    "margin": 2,
    "chroma": {
      "text": { "color": "$fg" },
      "error": { "color": "$bg", "background_color": "$red" },
      "comment": { "color": "$dim", "italic": true },
      "comment_preproc": { "color": "$cyan" },
      "keyword": { "color": "$magenta" },
      "keyword_reserved": { "color": "$magenta" },
      "keyword_namespace": { "color": "$red" },
      "keyword_type": { "color": "$cyan" },
      "operator": { "color": "$cyan" },
      "punctuation": { "color": "$fg" },
      "name": { "color": "$fg" },
      "name_builtin": { "color": "$red" },
      "name_tag": { "color": "$red" },
      "name_attribute": { "color": "$yellow" },
      "name_class": { "color": "$yellow", "bold": true },
      "name_constant": { "color": "$yellow" },
      "name_decorator": { "color": "$yellow" },
      "name_function": { "color": "$blue" },
      "literal_number": { "color": "$yellow" },
      "literal_string": { "color": "$green" },
      "literal_string_escape": { "color": "$cyan" },
      "generic_deleted": { "color": "$red" },
      "generic_emph": { "italic": true },
      "generic_inserted": { "color": "$green" },
      "generic_strong": { "bold": true },
      "generic_subheading": { "color": "$dim" },
      "background": { "background_color": "$bg_alt" }
    }
  },
  "table": {},
  "definition_list": {},
  "definition_term": {},
  "definition_description": { "block_prefix": "\n→ " },
  "html_block": {},
  "html_span": {}
}
EOT

echo "$theme" > "$HOME/.cache/theme"

# kitty relee config con SIGUSR1 (barato)
pkill -USR1 -x kitty 2>/dev/null

# sketchybar: aplicar colores en vivo SIN --reload (eso reconstruye todo y laguea).
# Repintamos lo estatico del tema al instante; los items de datos toman el color
# nuevo en su proximo tick (1-3s), que para el preview se ve fluido.
SB=$HOME/.local/bin/sketchybar
. "$HOME/.config/sketchybar/colors.sh"
"$SB" --bar color="$BAR_BG" border_color="$BORDER" >/dev/null 2>&1
"$SB" --set picker label.color="$ACCENT" background.color="$BORDER" >/dev/null 2>&1
# recolorea los items de datos al instante (scripts rapidos, no bloquea)
"$SB" --update >/dev/null 2>&1
# borde de ventanas (JankyBorders): seguir el acento del tema en vivo
BORDERS=$HOME/.local/bin/borders
[ -x "$BORDERS" ] && "$BORDERS" active_color="$ACCENT" inactive_color="$DIM" >/dev/null 2>&1
echo "tema aplicado: $name"
