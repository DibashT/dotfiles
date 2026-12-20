#!/bin/sh
# Clipboard history picker (fuzzel).
# cliphist entries are "id<TAB>preview": show the preview, return the id.
# Images are copied only: Ctrl+Shift+V is a terminal shortcut and cannot paste images.

if ! selected=$(cliphist list | fuzzel -d \
    --with-nth=2 --accept-nth=1 \
    --only-match --no-run-if-empty \
    --no-sort --cache=/dev/null --counter \
    --lines=11 --width=55 \
    --prompt='Clipboard > ')
then
  exit 0
fi

[ -n "$selected" ] || exit 0
id=$(printf '%s\n' "$selected" | head -n 1 | tr -cd '0-9')
[ -n "$id" ] || exit 0

# Preserve the stored MIME type instead of letting wl-copy guess.
mime=$(cliphist decode "$id" | file --mime-type -b -)
case "$mime" in
  image/*)
    cliphist decode "$id" | wl-copy --type "$mime"
    ;;
  *)
    cliphist decode "$id" | wl-copy && wtype -M ctrl -M shift -k v -m ctrl -m shift
    ;;
esac
