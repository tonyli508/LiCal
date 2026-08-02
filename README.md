# LiCal

LiCal is a calendar command line tool for Mac, mainly to find a slot for a new event.

It reads the events already on your calendar, keeps off your rest time, and tells you the
first gap a new event actually fits in. A meal event is put inside a meal window instead of
being kept out of it.

## Install

```sh
brew tap tonyli508/tap
brew install lical
```

Building from the tap needs Xcode 15.3 or newer. To install straight from this repository
without a tap:

```sh
brew install --HEAD https://raw.githubusercontent.com/tonyli508/LiCal/main/Formula/lical.rb
```

Or build it yourself:

```sh
swift build -c release
cp .build/release/lical /usr/local/bin
```

## Calendar access

macOS gives calendar access to the app lical runs from, not to lical itself, so the first run
puts up a prompt naming your terminal. If you turned it down, switch it back on under
**System Settings > Privacy & Security > Calendars** for Terminal, iTerm, or whichever app you
run lical from. `--help` and `--version` never ask.

## Use

Find the next free half hour:

```sh
lical slot
slot: 2026-07-27 13:00 to 2026-07-27 13:30
```

Find 45 minutes for a meeting, searching two weeks ahead:

```sh
lical slot --duration 45 --days 14
```

Find a lunch meeting, which is allowed to take the lunch window:

```sh
lical slot --duration 60 --kind meal
```

Book something, which is refused if it clashes:

```sh
lical add --title "Design review" --start-date "2026-07-27 13:00" --end-date "2026-07-27 14:00"
```

List what is already booked:

```sh
lical retrieve --days 3
lical retrieve --days 3 --source   # as JSON
```

Dates accept `2026-07-27 13:00`, `Jul 27, 13:00`, `27, 13:00`, `13:00`, or `in 30 mins`.

### Trello cards

`create`, and `slot --card`, hand the work to a findslot service that assigns a Trello card and
picks the time itself. It is not part of this repository, and its address is not built into the
binary, so point `LICAL_SERVICE_URL` at your own:

```sh
export LICAL_SERVICE_URL="http://192.168.1.20:8080"
lical slot --search "design review"
```

Without it those two commands say so and stop. `slot` and `add` never touch it.

### Rest time

Slot searches keep off sleep, and keep work off meal times:

| Period | Time | Blocks work | Blocks meals |
| --- | --- | --- | --- |
| Sleep | 23:00 - 07:00 | yes | yes |
| Lunch | 12:00 - 13:00 | yes | no |
| Dinner | 18:30 - 19:30 | yes | no |

These are the defaults in `RestPeriod.defaults`. They are not configurable from the command
line yet.

## Develop

```sh
swift build
swift test
```

Xcode opens `Package.swift` directly, there is no separate project file.

## Releasing

1. Bump `version` in `Sources/lical/main.swift` and commit it.
2. Tag and push:
   ```sh
   git tag v1.2.0 && git push origin v1.2.0
   ```

The release workflow does the rest. It refuses a tag that `--version` disagrees with, runs the
tests and the release build, checksums the source tarball, rewrites `url` and `sha256` in
`Formula/lical.rb` on main, and cuts the GitHub release with the formula attached.

The formula still has to reach the tap. Set a `HOMEBREW_TAP_TOKEN` secret holding a token with
write access to `tonyli508/homebrew-tap` and the workflow pushes it there as well, otherwise
copy `Formula/lical.rb` across by hand.

Then check it installs:

```sh
brew install --build-from-source lical
brew test lical
brew audit --strict --online lical
```

The formula lets SwiftPM fetch swift-argument-parser while it builds. That is fine for a
personal tap, but homebrew-core would want the dependency vendored as a `resource` block, on
top of its notability rules.
