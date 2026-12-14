#!/bin/zsh
cd "${0:A:h}"
engine=/Applications/Godot.app/Contents/MacOS/Godot
if [[ ! -x "$engine" ]]; then
  engine="$(command -v godot)" || { print '请用 Godot 4.8 打开 project.godot'; exit 1; }
fi
if [[ ! -e .godot/maplewood-imported ]] || [[ -n "$(find art game scenes -type f -newer .godot/maplewood-imported -print -quit)" ]]; then
  "$engine" --headless --path "$PWD" --import --quiet || exit 1
  touch .godot/maplewood-imported
fi
exec "$engine" --path "$PWD"
