@guidelines/ARCHITECTURE.md

# Train Switcher: Rail Rush (formerly Switchman, Serbian: Skretničar)

An offline mobile game about trains and switches, played in landscape. Ride is the main mode; Junction (from 1.1,
Nick 10.12.) is a second, non-competitive mode of levels with gifts built on the Endless engine (Endless itself stays
hidden, its route is commented out).
Every agreed game and business decision is in [`docs/DECISIONS.html`](docs/DECISIONS.html), grouped by topic and
only the current state. It is the single source of truth: when a decision changes, change that file and the code
together. Technical rules are not there; they live in `guidelines/` (shared subrepo).

**Git: every change goes through a pull request. This is mandatory.**
- Never commit or push to `develop` or `main` directly, and never leave commits on a local `develop`. Before the first
  commit of a task run `git branch --show-current`; if it says `develop` or `main`, create a branch `claude/<topic>`
  first.
- One task, one branch, one pull request (`gh pr create --base develop`), merged with a merge commit like the earlier
  ones. Keep the branch to one or a few meaningful commits; do not scatter small ones.
- Merge a pull request only when the user says to. Docs, `TODO.html` and config follow the same rule as code.

**Open work lives in [`docs/TODO.html`](docs/TODO.html)** (things to fix, check or add, so nothing is forgotten). It is
checked, not just kept:
- At the start of every task, read the open items; if one touches the task, say so.
- Whenever you notice something that should be fixed, checked or added and it is not done in the same change, add it
  to `TODO.html` right away (area, one sentence what, one sentence why, a priority). Do not leave it only in chat.
- When a change finishes an item, mark it `data-status="done"` in the same commit. Never delete an item without the
  user's ok.
- Before every commit, scan the open items for ones this change finishes or makes wrong.

**Releasing:** the workflows come from `guidelines/templates/ci` and follow `guidelines/docs/ci.md`.
`tool/release.sh <skip|internal|internal+closed-testing|closed-testing|open-testing|production> [completed|draft|inProgress] [user_fraction]`
starts the "Android Release Build" workflow on GitHub for the current branch (it publishes to Play;
`internal+closed-testing` builds once and puts the same bundle on both test tracks, use it instead of two runs), refuses when the
branch differs from GitHub, and prints the run's link. Releases go from `develop`. Run it only when the user explicitly
asks for a release, with the track they named; open testing and production only when the user named that track in the
same request. The workflow refuses closed testing, open testing and production from any branch but `develop` or
`main`, runs one release at a time, and after a deploy creates the tag `v<version>+<build>` with a GitHub Release
holding the bundle.
A version name that ends in `-test` (the workflow input `version`, e.g. `1.0.0-test`) opens every Junction level for testing
(`JunctionLevels.allOpen`, Nick 28.12.). Such a build goes only to internal or closed testing; never promote it to open
testing or production.

Read `DECISIONS.html` before changing game rules, values or looks.

## Game rules (short)

- **Endless**: trains leave a tunnel; the player taps switches so every train reaches the station
  of its colour. A life is lost only at a wrong station; 3 lives. Trains never collide, whatever
  the player does (the planner reserves every way a train could go).
- **Ride**: the player's train drives on its own and the camera follows it. Before every junction
  (2 to 4 tracks, each with one station) a sign shows the station colours; a tap on a track or a sign
  row picks that track, a tap anywhere else moves the lever to the next track. The right track is the one whose colour has passengers on board.
  The sign never lies and there is always enough time.
  Gifts on a track: a life, a rocket (builds up to 350 km/h more and to at least 600, every track right for a few seconds), a shield (no
  mistake costs a life for a few seconds), slow motion (half speed), a magnet (the right station also
  pulls in everyone waiting at the other platforms) or an extra car (a car in a missing colour joins for a while); sometimes two tracks are right and one has a
  gift, sometimes a gift on a wrong track is bait. Rarely, where there is more to choose from, one platform is packed
  with 10 people: usually a right one, sometimes a wrong one as bait. Roadworks come only where two tracks
  are right. A tap on the speedometer adds speed (up to 100 km/h); the train speeds up on its own to 400.
  Seen from the side: a game always starts by day, then day and night take turns by the time of the game alone (70 s of day, 40 s of night; no mistake, station or tunnel changes it), and a tunnel before
  every 10th junction leads to the next of six worlds (looks only).
- **Junction**: levels on the Endless map (same planner and guarantees): deliver N trains with one life (one mistake ends the level, Nick 11.12.), 3 stars, 1 after a rewarded continue,
  no score or leaderboard. 100 fixed levels in 10 chapters, each its own landscape on the map and on the board (every 5th a boss, Nick 28.12.), endless generated "extra lines" after
  100, and an offline daily level (the same for everyone by date). Twists: colour task, night, dusk, express
  only, three tunnels, stations that change colour (only colours no train on the track carries; nothing leaves
  during the announcement), golden trains (worth 3), the same number for every station, wind (turns a switch) and ice (the first tap
  only breaks it), both announced and only when the planner still finds a way to save every train. First clear: a stash gift (shield, magnet or car, never a rocket); seven chapters unlock a
  locomotive found only there. The tunnel glows neutral before a train leaves.

## Features in `app/`

| Feature | Storage | Notes |
|---------|---------|-------|
| `endless` | none | pure Dart simulation, config in `endless_config.dart` |
| `junction` | shared_preferences | levels on the endless simulation (`junction_levels.dart`), stars, gifts, daily level |
| `ride` | none | pure Dart simulation, config in `ride_config.dart` |
| `railway` | none | what both simulations are made of: train and station colours, points on a track, effects, banners, the difficulty curve. It uses no other feature; a type goes here only when both `endless` and `ride` need it |
| `scores` | shared_preferences | best score per mode (`GameMode`) |
| `settings` | shared_preferences | music on/off, sound effects on/off, language |
| `leaderboard` | Game Center / Play Games (games_services), shared_preferences | ride points, top speed as score tag; unsent best kept until online |
| `suggestions` | Firebase (Firestore, anonymous auth) | player suggestions |

Firebase Analytics and Crashlytics (Android only) start in `core/config/firebase_config.dart`.
Diagnostics (`core/diagnostics/`): every uncaught error and every unexpected caught one (`FailureMapper` reports
it) goes to Crashlytics with the scene (ride speed, score, junction) and breadcrumbs (`Diagnostics.log`);
`FrameWatch` reports frozen frames, stutter and main-thread stalls. Expected failures (offline, not signed in)
are only breadcrumbs, except a closed Google sign-in, which is reported (a wrong console setup looks the same). Nothing there may call a platform channel per frame.
| `audio` | none | every sound is synthesized in Dart and played with audioplayers; station announcements use the phone's voice (`Voice.kt`, started only before the first announcement, never on the main thread) |
| `garage` | shared_preferences | 29 locomotives (Classic and Steam free, the rest by milestones) and 7 from Junction (never bought); look, horn, announcement and start speed only |
| `haptics` | none | vibration (package vibration), switch in settings |
| `stats` | shared_preferences | lifetime ride statistics (statistics screen) |
| `achievements` | Play Games (games_services), shared_preferences | 17 achievements sent at the end of a game; IDs in `achievement_ids.dart` |
| `daily` | shared_preferences | 7-day daily reward into the stash (used with buttons during a ride), streak, 3 daily missions (easy/medium/hard, 1–3 stars) |
| `reminder` | flutter_local_notifications | a local notification at 6 PM only after 3, 7 and 14 days without opening the game, then none (Remote Config) |
| `ads` | google_mobile_ads (AdMob + UMP), shared_preferences, Firebase Remote Config | rewarded, full-screen and banner ads from 1.1 (the banner widget is `core/ads/ad_banner.dart`); IDs from `config/env.json`; ad timing from Remote Config, which decides without limits in code (Nick 29.12., `ad_policy_remote_config_service.dart`, defaults `AppBehaviorConfig`) |
| `analytics` | Firebase Analytics | own events for the ad model (rides, rewarded ads, revenue per impression); list in `DECISIONS.html` section 14. `ads` and `reminder` only report what happened (synchronous streams); `LogAdEvents` and `LogAppOpens`, started in `main.dart`, log it |
| `sharing` | none | share a record with the game's Play link (share_plus) |
| `review` | shared_preferences | ask for a review at most once in 30 days (in_app_review) |

The simulations (`EndlessGame`, `RideGame` and their trains and junctions) are mutable engines
that change every frame; they are not entities and are in `domain/logic/`. Their config classes are immutable.

`ui/home` has a bottom navigation bar (home, leaderboard; Nick 26.12.) and shows `scores`, `leaderboard`, `daily`, `garage`, `ads` and `achievements`; `ui/info` (how to play) has no
feature. `ui/endless` is hidden: its route is commented out in `AppRoute` and `AppRouter`. A route's name (`/ride`) is
the screen name in Analytics and Crashlytics, so it never changes.

The game is offline. The only exceptions (Nick, 29.11.): the ride leaderboard on Game Center and Google
Play Games (one list, points only, all time only: top 20 and the player's own place, Nick 3.12.) sending suggestions to Firestore, Firebase Analytics and Crashlytics (Nick, 3.12.),
Play Games achievements and AdMob ads (Nick, 3.12., from 1.1), Firebase Remote Config and A/B Testing for ad timing only (Nick, 7.12.). Every ad format is allowed (Nick, 6.12.) within AdMob and Google Play rules; banners on menus
from 8.12. Do not add without agreement: anything else online (no online daily challenge; Junction's daily level is
offline, Nick 10.12.; no own backend), coins, new game modes.

## Rewarded ads and statistics

Rewarded ads, only when the player picks one: continue with 1 life (once per game, a 5 s offer, never in the tutorial),
double the daily reward, save the streak after one missed day (at most once a week), swap one daily mission a day,
a power-up of the player's choice for the stash on home (shield, magnet, car or life; at most 3 a day, Nick 11.12.), a gift for the stash on the end screen (at most 2 a day, Nick 8.12.); in
Junction: continue after the mistake (once per level, then 1 star), double the gifts of a first clear, skip a level
after 3 fails (Nick 10.12.). A banner
at the bottom of home and under the end screen (Nick, 8.12.; `banners_on` in Remote Config). A full-screen ad only when leaving the end screen: at most every
3rd game (rides and Junction levels counted together), 3 minutes apart, never in the first 5 games or within a minute of a rewarded ad (`AppBehaviorConfig`, the defaults; Remote Config decides, without limits in code, Nick 29.12.). Never during a ride.

A game is recorded when it ends: best score on the device, statistics, daily missions, achievements, and the leaderboard
(points, top speed).

## UI languages

`app_en.arb` (template), `app_sr.arb` (Latin script, Ekavian), and `es`, `pt`, `fr`, `de`, `it`, `ru`,
`tr`, `zh`, `ja`, `ko`, `hi`, `nl`, `sv`, `da`, `nb`, `fi`, `pl`, `cs`, `zh_Hant` (Traditional Chinese), `he`, `ar`. A new
key goes into all 23 files. The list is `core/config/supported_language.dart` (and `CFBundleLocalizations` in
`ios/Runner/Info.plist`).

Arabic and Hebrew read right to left: use `EdgeInsetsDirectional` and `AlignmentDirectional` in menus and text rows;
the ride's top row and every counter stay left to right.

## Tests

No unit tests and nothing that slows down the build. Only tests of the main game functionality
(`test/endless_game_test.dart`, `test/ride_game_test.dart`): no collisions, perfect play never
loses a life (also on every Junction level and daily level), the ride sign never lies, the player always has enough time (also when tapping the
speedometer), roadworks only where two tracks are right. Run `flutter test`
before committing.

## Code style exception

`page_width: 120` for `dart format`.
