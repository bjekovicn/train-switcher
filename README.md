# Train Switcher: Rail Rush

Offline mobile game about trains and switches (Flutter, landscape), with two modes:

- **Endless**: set the switches and send every train to the station of its colour.
- **Ride**: drive your own train and pick the right track at every junction.

## Architecture

![How the app is put together](docs/architecture.svg)

The picture is drawn from the code (`python3 guidelines/tool/make_architecture.py`).
The rules behind it are in [`guidelines/`](guidelines/ARCHITECTURE.md).

Decisions: [`docs/DECISIONS.html`](docs/DECISIONS.html). Rules for the code: [`CLAUDE.md`](CLAUDE.md)
and the shared guidelines in `guidelines/` (git submodule).

## Setup

```sh
git submodule update --init
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## CI

`flutter-guidelines` is private, so CI needs a repository secret `GUIDELINES_TOKEN`: a
fine-grained token with read access (Contents: read) to `bjekovicn/flutter-guidelines` and
`bjekovicn/train-switchman`.

## Checks

```sh
./guidelines/tool/check_rules.sh
flutter analyze
flutter test
```

The Fredoka font (`assets/fonts`) is under the SIL Open Font License (`assets/fonts/OFL.txt`).
