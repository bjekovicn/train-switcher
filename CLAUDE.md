@guidelines/ARCHITECTURE.md

# Switchman (working title, Serbian: Skretničar)

An offline mobile game about trains and switches, played in landscape. One app with two modes.
Every agreed decision is in [`docs/DECISIONS.md`](docs/DECISIONS.md); read it before changing
game rules, values or looks.

## Game rules (short)

- **Endless**: trains leave a tunnel; the player taps switches so every train reaches the station
  of its colour. A life is lost only at a wrong station; 3 lives. Trains never collide, whatever
  the player does (the planner reserves every way a train could go).
- **Ride**: the player's train drives on its own and the camera follows it. Before every junction
  (2 to 4 tracks, each with one station) a sign shows the station colours; a tap on a track or a sign
  row picks that track, a tap anywhere else moves the lever to the next track. The right track is the one whose colour has passengers on board.
  The sign never lies and there is always enough time.
  Gifts on a track: a life, a rocket (3x speed, every track right for a few seconds), a shield (no
  mistake costs a life for a few seconds), slow motion (half speed) or a magnet (the right station also
  pulls in everyone waiting at the other platforms); sometimes two tracks are right and one has a gift,
  sometimes a gift on a wrong track is bait.

## Features in `app/`

| Feature | Storage | Notes |
|---------|---------|-------|
| `endless` | none | pure Dart simulation, config in `endless_config.dart` |
| `ride` | none | pure Dart simulation, config in `ride_config.dart` |
| `common` | none | shared domain types (colours, banners, curves) |
| `scores` | shared_preferences | best score per mode |
| `settings` | shared_preferences | sound on/off |
| `audio` | none | every sound is synthesized in Dart and played with audioplayers |

The simulations (`EndlessGame`, `RideGame` and their trains and junctions) are mutable engines
that change every frame; they are not entities. Their config classes are immutable.

Do not add without agreement: anything online (the game is strictly offline: no daily
challenge, no leaderboards, no backend), ads, coins, new game modes.

## Rewarded ads and statistics

No ads yet. A game is recorded (best score) when it ends.

## UI languages

`app_en.arb` (template) and `app_sr.arb` (Latin script, Ekavian). In-game text is English by
default; other languages come through translation.

## Tests

No unit tests and nothing that slows down the build. Only tests of the main game functionality
(`test/endless_game_test.dart`, `test/ride_game_test.dart`): no collisions, perfect play never
loses a life, the ride sign never lies, the player always has enough time. Run `flutter test`
before committing.

## Code style exception

`page_width: 120` for `dart format`.
