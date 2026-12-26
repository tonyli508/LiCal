# LiCal

**Book time on your Mac's calendar from the terminal, without landing on a meeting, your lunch, or
your evening.**

![lical booking deep work and a lunch around existing meetings](demo/demo.gif)

```sh
lical book "Deep work" 90m                    # next free 90 minutes in your working hours
lical book "Lunch with Sam" 1h --kind meal    # goes in the lunch window, work never does
lical slot --duration 45m --json              # only look, for scripts and AI agents
```

- **Knows when you rest.** Work stays inside working hours and off meals, meals go in meal
  windows, and nothing lands on sleep. [Set your own hours](#config-file).
- **Knows what is really busy.** Declined invitations and events marked free do not block a slot,
  an out-of-office day does. [The full rule](#what-counts-as-busy).
- **Works with the calendars you have.** It reads whatever the Calendar app shows, such as iCloud,
  Google or Exchange, and needs no account or API key of its own.

## Install

```sh
brew install tonyli508/tap/lical
```

Use the full name. Homebrew 6 runs a third-party formula only once you trust it, and installing by
full name trusts just this one. If you already tapped `tonyli508/tap`, run
`brew trust --formula tonyli508/tap/lical` first.

Building needs Xcode 15.3 or newer. To build the latest `main` instead of the release:

```sh
brew install --HEAD tonyli508/tap/lical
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

`book` takes the slot `slot` would offer, and the same options. To only look, find the next free
half hour:

```sh
lical slot
slot: 2026-07-27 13:00 to 2026-07-27 13:30
```

Find 45 minutes for a meeting, searching two weeks ahead:

```sh
lical slot --duration 45m --days 14
```

Book a time you already picked, which is refused if it clashes:

```sh
lical add --title "Design review" --start-date "2026-07-27 13:00" --end-date "2026-07-27 14:00"
```

List what is already booked:

```sh
lical retrieve --days 3
```

Dates accept `2026-07-27 13:00`, `Jul 27, 13:00`, `27, 13:00`, `13:00`, or `in 30 mins`.
Durations accept `90m`, `1h`, `1h30m`, or a bare number of minutes.

### Scripts and AI agents

`slot`, `book`, `add` and `retrieve` take `--json`. The result is one line on stdout, with dates
in epoch milliseconds, and problems go to stderr:

| Command | Prints |
| --- | --- |
| `slot --json` | `{"startDate": ..., "endDate": ...}` |
| `book --json`, `add --json` | `{"created": true, "event": {...}, "clashes": []}` |
| `retrieve --json` | `[{"id": ..., "title": ..., "startDate": ..., "endDate": ...}]` |

`event` and `clashes` hold events shaped like the ones from `retrieve`. When `add` is refused
for a clash, `created` is false, `event` is left out, and `clashes` lists what is in the way.

| Exit code | Meaning |
| --- | --- |
| 0 | done |
| 1 | no free slot, or a clash |
| 2 | could not run: no calendar access, a broken config file, or the event did not save |
| 64 | bad arguments |

### What counts as busy

`slot` and `book` keep off, and `add` reports as a clash, every event in the calendars it reads (all of
them, unless the config file lists some) except:

- cancelled events and invitations you declined
- events marked free ("Show as: Free")
- all-day events, unless marked busy, like an out-of-office day

Tentative events and invitations you have not answered still count as busy.

### Rest time

Slot searches keep off sleep, keep work off meal times, and keep work inside working hours:

| Period | Default | Blocks work | Blocks meals |
| --- | --- | --- | --- |
| Sleep | 23:00 - 07:00 | yes | yes |
| Lunch | 12:00 - 13:00 | yes | no |
| Dinner | 18:30 - 19:30 | yes | no |
| Outside work hours | before 09:00, after 17:00, and all of Saturday and Sunday | yes | no |

### Config file

Set your own hours and calendars in `~/.config/lical/config.json`. Every setting is optional,
and one left out keeps its default:

```json
{
  "sleep": "23:30-09:00",
  "meals": ["13:00-14:00", "18:30-19:30"],
  "workHours": "09:30-17:30",
  "workDays": ["mon", "tue", "wed", "thu", "fri"],
  "calendars": ["Work", "Home"],
  "newEventCalendar": "Work"
}
```

- `sleep` may run past midnight, `workHours` may not.
- `meals` can be an empty list for no meal windows.
- `calendars` are the ones `slot`, `book` and `add` check for clashes. Leave it out to check every
  calendar. `retrieve` always lists every calendar.
- `newEventCalendar` is where `book` and `add` put new events, instead of your default calendar.

`lical calendars` lists the names to use. A misspelt setting or calendar name stops the
command with a message, rather than quietly falling back to the default.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for building, testing and releasing.
