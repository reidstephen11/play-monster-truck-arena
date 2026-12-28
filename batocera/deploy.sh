#!/bin/bash
# Installs the game on the Batocera PC. Run from the project folder: bash batocera/deploy.sh [host]
# Run again after any game update; the best score is kept. There is no build step.
set -euo pipefail
cd "$(dirname "$0")/.."
HOST="${1:-batocera-nuc.local}"
ELECTRON=v45.2.0
if [ -z "${BATOCERA_PASSWORD:-}" ]; then read -rsp "Batocera root password: " BATOCERA_PASSWORD; echo; fi
export SSHPASS="$BATOCERA_PASSWORD"
SSH=(sshpass -e ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
DEST=/userdata/system/monster-truck-arena

# The game runs inside Electron. Over the Cape and 4WD Simulator already have a copy on the box
# (with the printing library Electron needs), so borrow theirs rather than downloading it again.
"${SSH[@]}" "root@$HOST" "
  if [ ! -x $DEST/monster-truck-arena ]; then
    SRC=
    for d in over-the-cape 4wd-simulator; do [ -x /userdata/system/\$d/\$d ] && SRC=\$d && break; done
    if [ -n \"\$SRC\" ]; then
      mkdir -p $DEST && cp -a /userdata/system/\$SRC/. $DEST/ && rm -rf $DEST/resources/app && mv $DEST/\$SRC $DEST/monster-truck-arena
    else
      echo NEED_ELECTRON
    fi
  fi
  mkdir -p $DEST/resources/app/game" | tee /tmp/mta-deploy.$$
if grep -q NEED_ELECTRON /tmp/mta-deploy.$$; then
  # Neither of the other games is installed: fetch Electron, and the printing library from Debian 12.
  CUPS=$(mktemp -d)
  curl -fsSL -o "$CUPS/cups.deb" https://deb.debian.org/debian/pool/main/c/cups/libcups2_2.4.2-3+deb12u9_amd64.deb
  (cd "$CUPS" && bsdtar -xf cups.deb && bsdtar -xf data.tar.xz)
  "${SSH[@]}" "root@$HOST" "
    curl -fsSL -o /tmp/electron.zip https://github.com/electron/electron/releases/download/$ELECTRON/electron-$ELECTRON-linux-x64.zip
    mkdir -p $DEST && unzip -q -o /tmp/electron.zip -d $DEST && rm /tmp/electron.zip
    mv $DEST/electron $DEST/monster-truck-arena && mkdir -p $DEST/resources/app/game"
  rsync -aL -e "${SSH[*]}" "$CUPS/usr/lib/x86_64-linux-gnu/libcups.so.2" "root@$HOST:$DEST/"
fi
rm -f /tmp/mta-deploy.$$
rsync -a --delete -e "${SSH[*]}" --exclude game batocera/app/ "root@$HOST:$DEST/resources/app/"
rsync -a --delete -e "${SSH[*]}" index.html vendor textures "root@$HOST:$DEST/resources/app/game/"
rsync -a -e "${SSH[*]}" "batocera/Monster Truck Arena.sh" "root@$HOST:/userdata/roms/ports/"
"${SSH[@]}" "root@$HOST" "
  chmod +x '/userdata/roms/ports/Monster Truck Arena.sh'
  # 30 W while playing; the default 15 W starves the graphics chip.
  grep -q 'Monster Truck Arena.sh\"\].tdp' /userdata/system/batocera.conf ||
    echo 'ports[\"Monster Truck Arena.sh\"].tdp=85' >> /userdata/system/batocera.conf"
# Ports tile: cover picture and a menu entry, added once (play counts kept after that).
rsync -a -e "${SSH[*]}" batocera/cover.png "root@$HOST:/userdata/roms/ports/images/MonsterTruckArena.png"
"${SSH[@]}" "root@$HOST" '
  LIST=/userdata/roms/ports/gamelist.xml
  grep -q "Monster Truck Arena.sh" $LIST || sed -i "s|</gameList>|\t<game>\n\t\t<path>./Monster Truck Arena.sh</path>\n\t\t<name>Monster Truck Arena</name>\n\t\t<desc>Monster truck freestyle: big jumps, backflips, donuts and ten cars to crush. No clock: drive as long as you like.</desc>\n\t\t<genre>Racing, Driving</genre>\n\t\t<image>./images/MonsterTruckArena.png</image>\n\t\t<thumbnail>./images/MonsterTruckArena.png</thumbnail>\n\t\t<developer>Steve Reid</developer>\n\t\t<players>1</players>\n\t\t<lang>en</lang>\n\t</game>\n</gameList>|" $LIST
  curl -s http://localhost:1234/reloadgames >/dev/null || true'
echo "Installed on $HOST. In Batocera: Ports > Monster Truck Arena."
