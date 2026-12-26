#!/bin/bash
# Duck Marines (Tangram Games) para PortMaster — Smok v1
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
for d in "/${directory#/}/ports/duckmarines" "$SCRIPTDIR/duckmarines" "$SCRIPTDIR" /userdata/roms/ports/duckmarines /roms/ports/duckmarines /storage/roms/ports/duckmarines; do
  [ -f "$d/gamedata/main.lua" ] && { GAMEDIR="$d"; break; }
  [ -f "$d/duckmarines/gamedata/main.lua" ] && { GAMEDIR="$d/duckmarines"; break; }
done
[ -n "$GAMEDIR" ] || { echo "ERROR: duckmarines/gamedata/main.lua not found"; exit 1; }
CONFDIR="$GAMEDIR/conf"; mkdir -p "$CONFDIR"; cd "$GAMEDIR" || exit 1
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "=== Duck Marines PortMaster (Smok) v1 ==="; echo "GAMEDIR=$GAMEDIR CFW=${CFW_NAME:-?} arch=${DEVICE_ARCH:-?}"
export XDG_DATA_HOME="$CONFDIR" SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
source "$controlfolder/runtimes/love_11.5/love.txt"
$GPTOKEYB "$LOVE_GPTK" &
pm_platform_helper "$LOVE_BINARY"
$LOVE_RUN "$GAMEDIR/gamedata"; CODE=$?
echo "Duck Marines exited with code $CODE"; pm_finish; exit $CODE
