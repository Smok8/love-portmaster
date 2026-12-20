#!/bin/bash
# Not Tetris 2 (Stabyourself) para PortMaster — Smok v2
# Runtime love_11.5 incluido en PortMaster; no se empaqueta el motor.
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
source "$controlfolder/control.txt"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls
SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
GAMEDIR=""
for d in "/${directory#/}/ports/nottetris2" "$SCRIPTDIR/nottetris2" "$SCRIPTDIR" /userdata/roms/ports/nottetris2 /roms/ports/nottetris2 /storage/roms/ports/nottetris2; do
  [ -f "$d/gamedata/main.lua" ] && { GAMEDIR="$d"; break; }
  [ -f "$d/nottetris2/gamedata/main.lua" ] && { GAMEDIR="$d/nottetris2"; break; }
done
[ -n "$GAMEDIR" ] || { echo "ERROR: nottetris2/gamedata/main.lua not found"; exit 1; }
CONFDIR="$GAMEDIR/conf"; mkdir -p "$CONFDIR"; cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Not Tetris 2 PortMaster (Smok) v2 ==="; echo "GAMEDIR=$GAMEDIR CFW=${CFW_NAME:-?} arch=${DEVICE_ARCH:-?}"
export XDG_DATA_HOME="$CONFDIR" SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
source "$controlfolder/runtimes/love_11.5/love.txt"
$GPTOKEYB "$LOVE_GPTK" &
pm_platform_helper "$LOVE_BINARY"
$LOVE_RUN "$GAMEDIR/gamedata"; CODE=$?
echo "Not Tetris 2 exited with code $CODE"; pm_finish; exit $CODE
