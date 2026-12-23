# Etapa 3 — macOS nativo con yabai + skhd + SketchyBar

Tercera opción del repo, al lado de la configuración de Linux. La idea de fondo
es la misma de siempre: un tiling WM minimal, una barra propia y una terminal
que se ve igual en todas partes. Lo que cambia es el sistema abajo.

## La historia: VM → ALARM → nativo

1. **VM (Arch ARM en VMware Fusion)** — el punto de partida. Arch Linux ARM
   corriendo virtualizado sobre Apple Silicon, con **bspwm + polybar** (ver la
   carpeta `bspwm/` del repo). Funcionaba, pero una VM gasta batería y se siente
   invitada en su propia casa.
2. **ALARM (Arch Linux ARM nativo / Asahi)** — el intento de correr Arch directo
   sobre el M1. Más cerca del metal, pero el soporte gráfico todavía cojea en
   este hardware y terminó descartado.
3. **macOS nativo con AeroSpace** — en vez de pelear contra el Mac, se replica
   la experiencia de bspwm/polybar **encima de macOS**, sin tocar SIP.
4. **yabai + skhd** (dic 2026) — el reemplazo de AeroSpace. yabai usa los
   Spaces reales de macOS y, con SIP parcialmente desactivado, su *scripting
   addition* los crea, cambia y mueve al instante. skhd hace los atajos, como
   sxhkd con bspwm. Es lo más cercano a bspwm que hay en macOS.

`yabai` hace de tiling WM (el rol de bspwm), `skhd` de atajos (sxhkd) y
`SketchyBar` de barra (polybar). La terminal (`kitty`), el editor (`nvim`), los
temas y el `zsh` vienen de `compartido/`, así que todo se ve igual que en Linux.

![yabai + SketchyBar en el MacBook Air M1](../capturas/macos.png)

## Qué hay acá

| Carpeta | Qué es |
|---------|--------|
| `yabai/` | `yabairc` — layout bsp, gaps, reglas, signals hacia SketchyBar y los 5 Spaces — y `parches/`, los cambios propios que se aplican al compilar. Va en `~/.config/yabai/`. |
| `skhd/` | `skhdrc` — todos los atajos y los modos resize / tema / wallpaper. Va en `~/.config/skhd/`. |
| `sketchybar/` | La barra: `sketchybarrc`, `plugins/` (los dots de Spaces salen de `plugins/yabai.sh`), scripts de tema/toggle y las paletas en `themes/`. Va en `~/.config/sketchybar/`. |
| `kitty/` | `kitty.conf` (override macOS: sin barra de título, `Cmd+R` resize de splits) + `base.conf` y `color.ini` (copiados de `compartido/kitty`) + `quick-access-terminal.conf` (el scratchpad). Va en `~/.config/kitty/`. |
| `borders/` | `bordersrc` de **JankyBorders**: borde redondeado en la ventana activa con el color de acento del tema. Va en `~/.config/borders/`. |
| `zsh/` | `zshrc` único para macOS y Kali en OrbStack (lo propio de cada uno va en un bloque), más `lab.zsh` y `p10k.zsh` adaptados a macOS (rutas, BSD sed, pbcopy). |
| `instalar.sh` | El instalador: apps, herramientas, symlinks y autostart (ver abajo). |
| `launchagents/` | Los `.plist` que arrancan yabai, skhd, SketchyBar y JankyBorders al login (`~/Library/LaunchAgents/`). |

El editor `nvim` y las paletas base salen de `compartido/` (misma config que en
Linux); acá las paletas se copian además en `sketchybar/themes/` porque es desde
ahí donde las lee `set-theme.sh` en el Mac.

## yabai: fork, parche y SIP

- **Fork**: yabai upstream (7.1.25) no soporta todavía macOS 27, así que se
  compila el fork [`liam-mackie/yabai`](https://github.com/liam-mackie/yabai)
  en `v7.1.25-liam.1`. Antes de usarlo se revisó el diff contra upstream: solo
  agrega offsets/patrones del Dock de macOS 27, un cambio de Space por gesto
  sintético (`CGEventPost`, de InstantSpaceSwitcher, MIT) y arreglos de
  ventanas; nada de red ni ejecución de procesos.
- **Parche propio** (`yabai/parches/0001-barra-menu-oculta.patch`): desde macOS
  26 "ocultar la barra de menús" vive en `com.apple.controlcenter
  AutoHideMenuBarOption` y SkyLight sigue diciendo que está visible, así que
  yabai le reservaba 31 pt aunque estuviera oculta.
- **Firma**: los binarios se firman con un certificado autofirmado
  (`bitacora-codesign`, lo crea el instalador). Así el permiso de Accesibilidad
  queda atado al certificado y sobrevive a las recompilaciones.
- **SIP parcial**: solo se apagan `fs`, `debug` y `nvram` (lo mínimo que pide
  yabai); Kernel Integrity y Authenticated Root siguen activos. El `sudo` sin
  clave queda restringido a `yabai --load-sa` y fijado al **hash** del binario:
  como `~/.local/bin` es escribible por el usuario, sin el hash cualquier
  proceso podría cambiar el binario y correr como root.

## Instalación

Un solo script, sin Homebrew, para un Mac con Apple Silicon:

```sh
git clone https://github.com/braIntelligent/bitacora-m1.git ~/.local/share/bitacora-m1
cd ~/.local/share/bitacora-m1
sh macos/instalar.sh                    # todo: apps, herramientas, config y autostart
sh macos/instalar.sh --kali attacker    # además crea y enlaza una máquina Kali en OrbStack
sh macos/instalar.sh --solo-config      # solo enlaza la config, no descarga nada
sh macos/instalar.sh --tema rojo        # tema inicial (los de sketchybar/themes)
```

Qué hace, en orden:

1. **Apps** (si faltan): kitty (dmg oficial), OrbStack, y compila de fuente
   **yabai** (fork + parches), **skhd**, **SketchyBar** y **JankyBorders**
   (pide las Xcode Command Line Tools si no están). Crea el certificado de
   firma la primera vez.
2. **Herramientas** como binarios arm64 en `~/.local/bin`: `lsd`, `bat`,
   `zoxide`, `fzf`, `yazi`, `nvim`; **Hack Nerd Font** en `~/Library/Fonts`;
   powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting y el plugin
   `sudo` de oh-my-zsh (con checksum) en `~/.local/share/zsh/plugins`.
   Todas las versiones van fijas arriba del script.
3. **Config enlazada**: `~/.config/{yabai,skhd,sketchybar,kitty,borders,nvim}`,
   `~/.zshrc`, `~/.p10k.zsh` y `~/.config/lab.zsh` quedan como **symlinks a
   este repo**. Lo que cambies en la config aparece en `git status`; solo falta
   el commit. Lo que ya existía se respalda como `*.bak-FECHA`. También apaga
   "reorganizar Spaces automáticamente" (rompería `Alt+1..5`).
4. **Tema inicial** con `set-theme.sh` (si no había uno aplicado).
5. **Autostart**: instala los `.plist` de `launchagents/` (traen `__HOME__` y
   `__USER__` porque launchd no entiende `~` ni `$USER`) y los carga con
   `launchctl bootstrap`.
6. **Kali** (con `--kali NOMBRE`): crea la máquina en OrbStack si no existe y
   enlaza el mismo `zshrc` y `nvim` (OrbStack monta el Mac en `/Users`).

Se puede repetir: lo instalado se salta y lo que ya está bien enlazado no se toca.

**A mano** (macOS no deja automatizarlo; el script lo recuerda al final):

1. Accesibilidad para `~/.local/bin/yabai` y `~/.local/bin/skhd`.
2. **Activar** "Las pantallas tienen Spaces separados" en Escritorio y Dock.
3. SIP parcial desde recoveryOS:
   `csrutil enable --without fs --without debug --without nvram`, y en macOS
   `sudo nvram boot-args=-arm64e_preview_abi` + reiniciar.
4. La línea de `/private/etc/sudoers.d/yabai` con el hash del binario
   (repetir cada vez que se recompila yabai).
5. Copiar los fondos a `~/Pictures/wallpapers`.

Archivos de estado que generan los scripts (`sketchybar/colors.sh`, `mode`,
`target`, `kitty/theme.conf`, `nvim/colors/`) están en `.gitignore`.

`set-theme.sh` recolorea kitty, la barra, nvim, glow y el borde de JankyBorders
al cambiar de tema, así que todo va con el mismo acento.

### Barra y espacio superior

yabai reserva 36 pt arriba para SketchyBar (`external_bar`). `Alt+B` oculta la
barra y libera ese espacio (`external_bar off:0:0`), así la ventana queda de
borde a borde. `wallsync.sh` reaplica el fondo cuando se conecta o desconecta
una pantalla.

### Atajos clave (skhd, modificador `Alt`)

- `Alt+Enter` kitty · `Alt+Shift+Enter` terminal scratchpad · `Alt+F` Finder
- `Alt+1..5` Spaces · `Alt+Shift+1..5` mover ventana (el foco la sigue) · `Alt+Tab` Space anterior
- `Alt+H/J/K/L` foco · `Alt+Shift+H/J/K/L` intercambiar · `Alt+V` orientación del split · `Alt+Shift+0` balancear
- `Alt+T` flotante on/off · `Alt+Shift+F` zoom · `Alt+R` modo resize
- `Alt+M` minimizar · `Alt+Shift+M` restaurar todas · `Alt+B` ocultar barra · `Alt+Shift+B` barra lab/sys
- `Alt+Shift+T` temas · `Alt+Shift+W` wallpapers (selector con preview en vivo)

> Teclado **latino**: se evita `/`, `,` y las vocales con Option (son dead keys
> de tildes). Por eso los atajos usan consonantes y `Alt+T`/`Alt+R` en vez de
> `Alt+/`.
