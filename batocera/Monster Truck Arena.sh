#!/bin/bash
export DISPLAY="${DISPLAY:-:0.0}"
mkdir -p /userdata/saves/ports/MonsterTruckArena
export LD_LIBRARY_PATH=/userdata/system/monster-truck-arena
exec /userdata/system/monster-truck-arena/monster-truck-arena --no-sandbox > /userdata/system/logs/monster-truck-arena.log 2>&1
