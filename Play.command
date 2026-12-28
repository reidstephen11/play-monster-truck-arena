#!/bin/bash
# Double-click to play. Starts a tiny local web server for this folder and opens the game.
cd "$(dirname "$0")"
PORT=8795
# Chrome asks for many game files together on first load.
python3 -c 'import http.server as http, sys
http.ThreadingHTTPServer.request_queue_size = 128
http.test(HandlerClass=http.SimpleHTTPRequestHandler, port=int(sys.argv[1]), bind="127.0.0.1")' "$PORT" >/dev/null 2>&1 &
PID=$!
sleep 0.7
open "http://127.0.0.1:$PORT/"
echo "Monster Truck Arena is running. Close this window to stop it."
wait $PID
