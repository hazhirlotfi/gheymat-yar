# قیمت‌یار · Gheymat Yar

A Persian (RTL) price-tracking app built with Flutter. It follows live prices for
**currency & gold**, **cars**, **phones** and **laptops**, with search, filters
and a themeable UI.

## Features

- Live currency / gold rates (fed by the small Python server in `server/`)
- Currency page: dollar hero card, favourites (star any rate, shown on the home card), sort pills, a details page per rate with a drag-to-read chart, converter and crypto prices in USD, plus the approximate سکه امامی bubble on the gold tab. Chart history and crypto prices are sample data for now
- Cars, phones and laptops with images and price lists
- Search with filters across every category
- Light and dark mode (or follow the phone), picked under *پروفایل ← ظاهر برنامه* and saved on the device
- Cars: card grid with brand filter and a full details page (features, specs, price panel). Specs are sample data in `lib/features/cars/car_specs.dart`
- Watchlist tab (علاقه‌مندی‌ها): every starred rate or car in one place with live prices; stars live on rate rows, the rate details page and the car details page
- Currency converter between any two currencies, gold items or toman/rial (button on the currency page)
- Prices can be shown in toman or rial (settings); recent searches; stars also work on phones and laptops; rows flash green or red when a refreshed price changes; feedback sheet in the profile tab
- Last known rates are saved on the phone and shown (marked ذخیره‌شده) when the server can't be reached
- Gold calculator (gold tab): weight, purity, making charge, seller profit and tax from the day's 18-karat price
- Settings (پروفایل ← تنظیمات): text size, reduce animation, auto refresh interval for prices, haptics, clear favourites and reset. Stored on the device in `lib/core/settings.dart`
- Default orb avatar (`assets/images/avatar.jpg`)
- Cards with layered shadows for a little depth
- Light animations: soft page transitions, animated tabs, staggered home tiles

## Theme

Simple on purpose: a neutral base plus **one** blue accent, the same in both modes.

| | Light | Dark |
|---|---|---|
| Background | `#FFFFFF` | `#000000` |
| Cards | `#F4F5F7` | `#141416` |
| Text | `#0A0A0B` | `#F5F5F7` |
| Accent | `#1F6BFF` | `#1F6BFF` |

Green and red are used only for price up / down. The palettes live in
`lib/core/theme.dart` (`lightPalette`, `darkPalette`). The mode (روشن / تاریک /
خودکار) is stored on the device. Category cards use blue tints from `categoryDecks`
in `lib/features/categories/categories_page.dart`.

## Category photos

Each category card can show a blue-toned, transparent photo that fades into the card.
Set the `photo:` name on the category in `lib/features/categories/categories_page.dart`
(`allCategories`) and put the file in `assets/images/categories/`. Turn any photo into
the right style with the helper script (needs Pillow and numpy):

```bash
python3 tools/make_category_photo.py my_photo.jpg food
# -> assets/images/categories/food.webp
```

Or process a whole folder at once (files named `currency`, `appliances`, `gadgets`,
`food`, ... with any image extension):

```bash
python3 tools/make_category_photo.py --all my_photos/
```

Products on a white background are cut out automatically; ordinary photos are blended in.
Categories without a photo show the plain icon tile.

## Project layout

```
lib/
  main.dart               app shell, bottom navigation, tab animation
  core/                   theme, motion (transitions), shared widgets
  features/               home, categories, currency, cars, mobile, laptop,
                          search, account
server/                   Python rates collector + API (serves /rates)
assets/                   fonts and product images
.github/workflows/        build-apk.yml (builds the APK on GitHub)
```

## Run it locally

```bash
flutter pub get
flutter run -d web-server --web-port 8080     # or: flutter run (phone/emulator)
```

If pub.dev is blocked where you are, set the mirror variables **in the same
terminal** with `source`, not `bash`:

```bash
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

### Live rates server (optional)

`server/` has two ways to serve `GET /rates` (both listen on port 8000):

```bash
cd server
pip install -r requirements.txt
python rates_server.py                    # stdlib server, polls a TGJU service (TGJU_URL, default http://localhost:8787)
# or, with data collected into rates.json by collector.py:
uvicorn api:app --host 0.0.0.0 --port 8000
```

The app reads the address from `RATES_URL` (default `http://localhost:8000/rates`).
A phone can't reach your computer's `localhost`, so for a real APK point it at a
server the phone can open:

```bash
flutter run --dart-define=RATES_URL=https://your-server.example/rates
```

## Build an APK on GitHub (no local Android setup)

1. Create a new repository on GitHub and push this project to it (the `main` branch).
   ```bash
   git init && git add . && git commit -m "first commit"
   git branch -M main
   git remote add origin https://github.com/<you>/gheymat_yar.git
   git push -u origin main
   ```
2. Open the repo's **Actions** tab. The *Build APK* workflow starts on every push
   to `main`. You can also press **Run workflow** to start it by hand.
3. When it turns green (about 5–10 minutes), open the run and download
   **gheymat-yar-apk** from the *Artifacts* section at the bottom.
4. Unzip it. Install the file that matches your phone, usually
   `app-arm64-v8a-release.apk` (nearly all phones from the last years). If unsure,
   use `app-armeabi-v7a-release.apk` for old phones.
5. Allow *Install unknown apps* on the phone when asked, then open the APK.

**Set the rates server for the APK:** repo **Settings → Secrets and variables →
Actions → Variables → New repository variable**, name `RATES_URL`, value your
`https://…/rates` address. Without it the app falls back to `localhost` and the
rates page will show no live data.

**Make a Release with a download link:** tag a version and push it.

```bash
git tag v1.0.0 && git push origin v1.0.0
```

The workflow then attaches the APKs to a GitHub Release.

### About signing

The APK is currently signed with Flutter's *debug* key (see
`android/app/build.gradle.kts`). It installs and runs fine for personal use and
testing, but it can't be uploaded to Google Play or Cafe Bazaar-style stores as a
real release. When you publish, create your own keystore and add a
`signingConfig` for `release`.

## Troubleshooting

- **`authorization failed` from pub.dev**: use the mirror variables above with `source`.
- **Rates page is empty on the phone**: `RATES_URL` isn't set, or the server isn't reachable from the phone.
- **Build fails on GitHub**: open the failed step in the Actions log; the `flutter pub get` and `flutter build apk` steps print the exact error.
