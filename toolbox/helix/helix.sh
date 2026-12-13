#!/bin/sh
open -a XQuartz
sleep 2
DISPLAY=:0 /opt/X11/bin/xhost +localhost
(sleep 3; osascript -e 'tell application "XQuartz" to activate') &
docker run --rm \
  -e DISPLAY=host.docker.internal:0 \
  -e HOME=/tmp \
  -v "$(pwd)":/app \
  toolbox_helix