#!/bin/bash
# Remove the app behind a launcher entry: a local .desktop file is deleted,
# a Flatpak is uninstalled, and a pacman package is removed in a terminal.
#   remove-app.sh <desktop-id> <name>

id=${1:?usage: remove-app.sh <desktop-id> <name>}
name=${2:-$id}
file=${id%.desktop}.desktop

for dir in "${XDG_DATA_HOME:-$HOME/.local/share}/applications" $(tr ':' ' ' <<<"${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | sed 's#\([^ ]*\)#\1/applications#g'); do
  [[ -f $dir/$file ]] && { path=$dir/$file; break; }
done
[[ -n ${path-} ]] || { notify-send "Remove $name" "Can't find $file"; exit 1; }

if [[ $path == "$HOME"/* ]]; then
  rm -f -- "$path"
  update-desktop-database "${path%/*}" &>/dev/null
  notify-send "Removed $name"
elif command -v flatpak &>/dev/null && flatpak info "${file%.desktop}" &>/dev/null; then
  exec lyric-launch tui flatpak uninstall "${file%.desktop}"
elif pkg=$(pacman -Qoq "$path" 2>/dev/null); then
  exec lyric-launch tui bash -c "echo 'Uninstalling $name ($pkg)…'; sudo pacman -Rns $(printf %q "$pkg"); echo; read -n 1 -s -r -p 'Done. Press any key to close.'"
else
  notify-send "Remove $name" "No package owns $path"
  exit 1
fi
