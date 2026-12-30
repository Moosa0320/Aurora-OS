#!/bin/bash
export AURORA_SESSION=1 QT_QUICK_BACKEND=software QT_QUICK_CONTROLS_STYLE=Fusion
cd "$HOME/.local/share/aurora-lx"
if [ "$1" = 13 ]; then
    exec flock -n "$HOME/.local/share/aurora-lx/pet.lock" ./aurora --pet
fi
exec ./aurora --app "$1"
