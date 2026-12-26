#!/bin/bash
# Records demo/demo.gif without showing a real event.
#
# Before each take, make an empty calendar called "LiCal Demo" in the Calendar app. Delete it
# afterwards, which removes every event made here.
#
# Needs lical 1.4.0 or newer and vhs (brew install vhs).
set -euo pipefail
cd "$(dirname "$0")/.."

config="$HOME/.config/lical/config.json"
backup="$config.before-demo"

command -v vhs > /dev/null || { echo "vhs is missing: brew install vhs"; exit 1; }
lical book --help 2> /dev/null | grep -q "free slot and book it" || { echo "lical 1.4.0 or newer is needed"; exit 1; }
[ ! -e "$backup" ] || { echo "$backup is left from an earlier run, move it back to config.json first"; exit 1; }

# The demo reads and writes the demo calendar only. Your own config comes back however this ends.
restore() {
  rm -f "$config"
  if [ -e "$backup" ]; then mv "$backup" "$config"; fi
}
mkdir -p "$(dirname "$config")"
if [ -e "$config" ]; then mv "$config" "$backup"; fi
trap restore EXIT
echo '{"calendars": ["LiCal Demo"], "newEventCalendar": "LiCal Demo"}' > "$config"

# The next work day after today.
ahead=1
while [ "$(date -v+"${ahead}"d +%u)" -gt 5 ]; do ahead=$((ahead + 1)); done
day=$(date -v+"${ahead}"d +%Y-%m-%d)

add() {
  lical add --title "$1" --start-date "$2" --end-date "$3" > /dev/null || {
    echo "could not add \"$1\", is \"LiCal Demo\" there and empty?"
    exit 1
  }
}
# Fills the time until then, so the demo looks the same whenever it is recorded.
add "Time off" "$(date '+%Y-%m-%d %H:%M')" "$day 00:00"
add "Planning" "$day 09:00" "$day 10:30"
add "Design review" "$day 11:00" "$day 12:00"
add "1:1" "$day 14:00" "$day 15:00"

vhs demo/demo.tape
echo "recorded demo/demo.gif, now delete the LiCal Demo calendar"
