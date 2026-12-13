<p align="center">
  <img src="assets/app_icon.png" width="120" alt="GT7 Companion icon: a lime price tag with GT7 on it">
</p>

<h1 align="center">GT7 Companion</h1>

<p align="center">
  Know what to buy before it leaves the dealership.<br>
  A fan-made companion for Gran Turismo 7's Used and Legend car dealers, and your car collection.
</p>

---

Gran Turismo 7 rotates the cars at its **Used Car** and **Legend Car** dealers every few days, and a car you miss can take months to come back. GT7 Companion shows what is on sale today, how long each car stays, and which ones are still missing from your garage, and it can warn you when new cars arrive.

> Unofficial fan project. Not affiliated with or endorsed by Polyphony Digital or Sony Interactive Entertainment. "Gran Turismo" is a trademark of Sony Interactive Entertainment Inc.

## Features

- **Pit board** (home): the most urgent car you don't own yet, every car leaving within 48 hours sorted by urgency, and the total credits needed to buy them all.
- **Used and Legend dealers**: every car with its thumbnail, price, stock state and an estimated departure (*last day*, *2 d*, *3–5 d*). Filters: all, not owned, new, in stock, limited, owned, sold out.
- **Car sheet**: big thumbnail, price, departure gauge, stock, plus engine swap, reward and lottery info when the feed has them. Mark a car as owned in one tap.
- **Garage**: the full GT7 catalog (about 590 cars) with completion overall and by country, search by brand and model (accents and punctuation ignored), country filters and sorting.
- **Alerts**: a background check (about every 12 hours) notifies you when new cars appear at a dealer. You can turn it on or off for each dealer.
- **7 languages**: English, French, Spanish, German, Italian, Japanese and Portuguese. The app follows the system language, or you can pick one in Settings.
- **Works offline** from the last data it downloaded.

## Data sources

| Data | Source |
| --- | --- |
| Dealer rotations (prices, stock, estimated days left) | [ddm999/gt7info](https://github.com/ddm999/gt7info) (`data.json`), a community project |
| Full car catalog (names, brands, countries) | The official [GT7 car list](https://www.gran-turismo.com/gb/gt7/carlist/) page, read on the device |
| Car thumbnails | Loaded on demand from gran-turismo.com and cached on the device |

Your owned cars and settings stay on the device (`shared_preferences`). The app has no account and sends nothing anywhere.

Some dealer estimates are unknown: the feed sends `-2` for cars it has no history for. Those cars show no countdown and are listed after the cars that have one.

## Getting started

Requirements: Flutter 3.27 or newer. The project is developed and tested with Flutter 3.47.

```bash
git clone https://github.com/OkilSaber/gt7-companion.git
cd gt7-companion
flutter pub get
flutter run            # pick a device, or add -d <device id>
```

`flutter devices` lists the devices. Android and iOS are the main targets. macOS also works, without background alerts. On the web the browser blocks the catalog request (CORS), so the Garage only contains the cars currently at the dealers.

### Useful commands

```bash
flutter analyze
flutter test
flutter gen-l10n                                                # after editing a .arb file
dart run flutter_launcher_icons -f flutter_launcher_icons.yaml  # after changing assets/app_icon*.png
flutter build apk --release
flutter build ipa
```

## Project structure

```
lib/
├── main.dart                 App, bottom navigation, lifecycle (refresh on resume)
├── models/gt_data.dart       Feed models, tolerant JSON parsing, departure maths
├── providers/app_provider.dart   State: dealer data, catalog, owned cars, language
├── services/
│   ├── api_service.dart          Dealer feed + GT7 catalog fetch and parsing, caching
│   ├── background_service.dart   Periodic refresh (workmanager)
│   ├── notification_service.dart Alerts for new cars (localized, also in background)
│   └── storage_service.dart      shared_preferences wrapper
├── screens/                  Pit board, dealers, car sheet, garage, settings
├── widgets/                  Shared "Telemetry HUD" components
├── theme/hud_theme.dart      Colors, type scale, Material theme
├── utils/format.dart         Credits, dates, departure labels
└── l10n/                     app_*.arb translations (+ generated code)
assets/
├── app_icon*.png / .svg      App icon sources
├── fonts/                    Chakra Petch, JetBrains Mono (SIL OFL)
└── licenses/                 Font licenses
test/                         Unit and widget tests
```

## Adding a language

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_<code>.arb`, set `"@@locale"` and translate the values. Keep the `{placeholders}` and the plural syntax as they are.
2. Add the language to the picker in `lib/screens/about_screen.dart`.
3. Run `flutter gen-l10n` and `flutter test`. A test checks that every `.arb` file has the same keys.

## Background alerts: platform notes

- **Android**: WorkManager runs the check about every 12 hours when the device is online. The first run only records which cars are there, so it doesn't alert you about the whole dealer.
- **iOS**: Background App Refresh decides when the check runs, so it may be less often than every 12 hours and it never runs after the app is force-quit. The user must allow notifications, and Background App Refresh must be on.

## Known limitations

- The catalog is read from the official site's web bundle. If the site changes its format, the Garage falls back to the cars currently at the dealers until the parser is updated (see `test/api_parse_test.dart`).
- Departure estimates come from the community feed and are estimates.

## Credits

- Dealer data: [ddm999/gt7info](https://github.com/ddm999/gt7info)
- Fonts: [Chakra Petch](https://fonts.google.com/specimen/Chakra+Petch) and [JetBrains Mono](https://www.jetbrains.com/lp/mono/), SIL Open Font License. The icon lettering uses [Nunito](https://fonts.google.com/specimen/Nunito), converted to outlines.
- Made by [OkilSaber](https://github.com/OkilSaber).
