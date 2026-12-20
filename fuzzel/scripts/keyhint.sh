#!/bin/sh
# Sway keybindings cheatsheet (fuzzel) - parses live config so it never goes stale.
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sway/config.d"

entries=$(
  grep -h '^[[:space:]]*bindsym' "$CONFIG_DIR"/*.conf 2>/dev/null \
    | sed -e 's/^[[:space:]]*bindsym[[:space:]]*//' \
      -e 's/\$mod/Super/g' -e 's/\$left/h/g' -e 's/\$down/j/g' \
      -e 's/\$up/k/g' -e 's/\$right/l/g' -e 's/\$term/ghostty/g' \
      -e 's/\$menu/app-launcher/g' \
    | awk '!seen[$0]++' \
    | awk '
        function key_rank(k,   letters, i) {
          letters = "qwertyuiopasdfghjklzxcvbnm"
          if (k ~ /^[1-9]$/) return 10 + (k - 1)
          if (k == "0") return 19
          if (length(k) == 1) {
            i = index(letters, tolower(k))
            if (i > 0) return 30 + i
          }
          if (k == "minus") return 70
          if (k == "slash") return 71
          if (k == "space") return 72
          if (k == "Tab") return 73
          if (k == "Return") return 74
          if (k == "Escape") return 75
          if (k == "BackSpace") return 76
          if (k == "Print") return 77
          if (k ~ /^F[0-9]+$/) return 80 + substr(k, 2)
          if (k == "Up") return 100
          if (k == "Down") return 101
          if (k == "Left") return 102
          if (k == "Right") return 103
          return 200
        }
        {
          chord = $1
          if (chord ~ /\+f[0-9]+$/) {
            sub(/\+f/, "+F", chord)
            $1 = chord
          }
          n = split(chord, p, "+")
          key = p[n]
          if (chord ~ /^Super\+Shift\+/) mr = 1
          else if (chord ~ /^Super\+Ctrl\+/) mr = 2
          else if (chord ~ /^Super\+Alt\+/) mr = 3
          else if (chord ~ /^Super\+/) mr = 0
          else if (chord ~ /^Ctrl\+/) mr = 4
          else if (chord ~ /^Alt\+/) mr = 5
          else mr = 6
          printf "%03d\t%d\t%s\t%s\n", key_rank(key), mr, chord, $0
        }' \
    | LC_ALL=C sort -t "$(printf '\t')" -k1,1n -k2,2n -k3,3 \
    | cut -f4- \
    | awk '{ key=$1; $1=""; sub(/^ /, ""); pad = 18 - length(key); if (pad < 0) pad = 0; printf "%s%*s : %.80s\n", key, pad, "", $0 }'
)

[ -n "$entries" ] || exit 0

if [ "${1:-}" = "--list" ]; then
  printf '%s\n' "$entries"
  exit 0
fi

printf '%s\n' "$entries" | fuzzel -d \
  --lines=11 --width=55 --no-sort --cache=/dev/null --counter \
  --prompt='Sway keys > '
