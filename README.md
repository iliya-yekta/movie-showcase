# Movie Showcase

A modern, responsive Flutter app for discovering fictional movies and series. It uses a clean Architecture-inspired feature layout, Riverpod state management, Freezed + JSON serialization, SQLite, Dio, SharedPreferences, and an offline-first dummy catalog.

> **Current status:** Android, iOS, Windows, macOS, and Linux are supported targets. Web is intentionally out of scope. Home, Discover, Details, Favorites, and Watchlist are implemented, including SQLite-backed collection changes and slide transitions between navigation destinations. Account and Settings are still in progress.

## Table of contents

1. [What this app does](#what-this-app-does)
2. [Quick start](#quick-start)
3. [First demo login](#first-demo-login)
4. [Project architecture](#project-architecture)
5. [Folder guide](#folder-guide)
6. [Data sources](#data-sources)
7. [Dummy JSON format](#dummy-json-format)
8. [mockapi.io setup](#mockapiio-setup)
9. [SQLite and SharedPreferences](#sqlite-and-sharedpreferences)
10. [Brand and theme rules](#brand-and-theme-rules)
11. [Responsive behavior](#responsive-behavior)
12. [Logging and offline indicator](#logging-and-offline-indicator)
13. [Testing](#testing)
14. [Development commands](#development-commands)
15. [Adding a title or account](#adding-a-title-or-account)
16. [Common problems](#common-problems)
17. [Contributor rules](#contributor-rules)
18. [Roadmap](#roadmap)

---

## What this app does

### User features

- Browse popular and recommended movies and series.
- Search by title or genre.
- Filter the catalog by category.
- Open a title for artwork, rating, year, runtime, cast, synopsis, and more-like-this content.
- Add or remove a title from **Favorites** and **Watchlist**.
- Create and sign in to a local account.
- Save account and collection data between app restarts.
- Switch between light, dark, and system themes.
- Switch between bundled JSON data and a mockapi.io endpoint.
- See a clear Online / Offline badge without leaving the app.

### Beginner mental model

Think of the app in three layers:

1. **UI (Presentation):** Widgets and screens that the user sees.
2. **Rules (Domain):** What the app can do, independent of Flutter UI and databases.
3. **Data:** JSON, Dio, SQLite, and other places that store or retrieve information.

UI → Domain → Data is the intended dependency direction.

---

## Quick start

### 1. Install prerequisites

You need:

- Flutter **3.47.7 or later**.
- Dart **3.13.5 or later** (included with Flutter).
- Android Studio or VS Code with Flutter plugins for Android/iOS.
- Windows, Linux, or macOS tooling if building those desktop targets.

Check the installation:

```powershell
flutter doctor
flutter --version
```

Fix any `flutter doctor` items for the platform you intend to run.

### 2. Get packages

From the project root:

```powershell
flutter pub get
```

To update dependencies intentionally:

```powershell
flutter pub upgrade
flutter pub outdated
```

### 3. Generate Freezed and JSON files

The models in `lib/data/models` use `@freezed` and `json_serializable`. Generated files include:

- `*.freezed.dart`
- `*.g.dart`

After changing a model, run:

```powershell
dart run build_runner build
```

To regenerate without leaving old generated files behind:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

### 4. Run the app

Windows:

```powershell
flutter run -d windows
```

Android emulator or connected device:

```powershell
flutter devices
flutter run -d <device-id>
```

macOS:

```powershell
flutter run -d macos
```

Linux:

```powershell
flutter run -d linux
```

iOS (macOS only):

```powershell
flutter run -d ios
```

---

## First demo login

The local seed account is:

- **Email:** `demo@movies.com`
- **Password:** `demo1234`

This account is for development and UI testing only. It is stored in SQLite. It is **not** secure authentication and must not be used as a production login system.

---

## Project architecture

This project uses Clean Architecture principles plus a feature-first presentation structure.

```text
Presentation (widgets/screens/providers)
              ↓
Domain (entities/interfaces/use cases)
              ↓
Data (JSON/Dio/SQLite/SharedPreferences)
              ↓
External systems (filesystem, plugins, mock API)
```

### Why split the project?

- UI code can change without changing the database.
- JSON can be replaced with Dio or SQLite later.
- A model can be tested without opening a real screen.
- Search, auth, favorites, and watchlist rules can be reused by multiple pages.

### Riverpod 3

The app uses Riverpod 3 providers:

- `Provider`: shared services.
- `FutureProvider`: async catalog/loading operations.
- `AsyncNotifierProvider` / `NotifierProvider`: state that changes over time.
- `Provider.family`: one provider per title UID or account ID.

Use `AsyncValue` for loading, success, and error states rather than separate booleans.

---

## Folder guide

```text
lib/
  main.dart                         App startup
  app.dart                          Theme and MaterialApp.router

  core/
    database/                       SQLite + desktop FFI initialization
    error/                          Typed failure classes
    logging/                        Logger configuration
    network/                        Dio client/interceptors
    responsive/                     Breakpoints and adaptive widgets
    router/                         go_router route table
    storage/                        SharedPreferences wrapper
    theme/                          Palette and ThemeData

  data/
    datasources/                    Local JSON and remote API access
    models/                         Freezed + json_serializable models
    repositories/                   Data implementations

  domain/
    entities/                       UI-independent domain entities
    repositories/                   Abstract repository contracts
    usecases/                       Login/search/save/fetch operations

  presentation/
    pages/                          Full app screens
    providers/                      Riverpod providers
    widgets/                        Shared reusable UI

test/
  core/                             Responsive/logging tests
  data/                             JSON/Dio/SQLite tests
  presentation/                     Widget/interaction tests

assets/
  data/dummy_data.json              20-title + account data
  images/logo.png                   App logo
  posters/<uid>.png                 Local portrait artwork
  backdrops/<uid>.png               Local widescreen artwork

tools/
  generate_assets.py                Poster/backdrop/logo generator

android/ ios/ macos/ linux/ windows/ Platform runners
```

Do not move platform folders unless you know Flutter's platform tooling.

---

## Data sources

The app has two data modes:

| Mode | Source | Internet needed? | Main purpose |
|---|---|---:|---|
| Local | `assets/data/dummy_data.json` | No | Fast offline-first development |
| Remote | Dio → mockapi.io | Yes | Test real HTTP and JSON behavior |

The local datasource loads JSON through `rootBundle`. A custom generated model converts raw JSON into strongly typed Freezed objects.

The remote datasource is intended to call:

```text
GET https://<your-project>.mockapi.io/titles
```

### Source fallback

When the remote source fails:

1. Log the endpoint, status code, error type, and stack trace.
2. Show a clear offline or server-error state.
3. Offer retry.
4. Fall back to local JSON without crashing.

This behavior lets the app remain useful even if the project URL or internet is unavailable.

---

## Dummy JSON format

File:

```text
assets/data/dummy_data.json
```

The top-level object contains `titles` and `accounts` arrays.

### Title example

```json
{
  "uid": "t01",
  "title": "The Last Horizon",
  "type": "movie",
  "year": 2025,
  "releaseDate": "2025-03-14",
  "rating": 8.7,
  "voteCount": 1240,
  "runtime": 132,
  "seasons": null,
  "genres": ["Sci-Fi", "Adventure"],
  "tagline": "Beyond the edge, everything begins again.",
  "overview": "A deep-space mission crosses the last known horizon.",
  "poster": "assets/posters/t01.png",
  "backdrop": "assets/backdrops/t01.png",
  "cast": ["Mara Vance", "Idris Sol", "Elena Kade"],
  "creator": "Ari Ellison",
  "maturity": "PG-13",
  "isPopular": true,
  "isRecommended": true
}
```

### Title field definitions

| Field | Type | Meaning |
|---|---|---|
| `uid` | String | Stable local ID. Use this in SQLite favorites/watchlist. |
| `title` | String | Human-readable title. |
| `type` | `movie` or `series` | Controls labels and detail layout. |
| `year` | Number | Release year. |
| `releaseDate` | String | ISO date: `YYYY-MM-DD`. |
| `rating` | Number | Rating from 0–10. |
| `voteCount` | Number | Number of ratings. |
| `runtime` | Number or `null` | Movie runtime in minutes. |
| `seasons` | Number or `null` | Series season count. |
| `genres` | String array | Used by filter chips and search. |
| `tagline` | String | Short marketing text. |
| `overview` | String | Main synopsis. |
| `poster` | String | Bundled poster asset path. |
| `backdrop` | String | Bundled hero artwork path. |
| `cast` | String array | Actor names. |
| `creator` | String | Director or series creator. |
| `maturity` | String | Label such as `PG-13`, `TV-MA`, or `G`. |
| `isPopular` | Boolean | Shows in Popular sections. |
| `isRecommended` | Boolean | Shows in Recommended sections. |

### Account example

```json
{
  "id": "acc-1",
  "name": "Demo Viewer",
  "email": "demo@movies.com",
  "password": "demo1234",
  "favoriteIds": ["t01", "t05", "t09"],
  "watchlistIds": ["t03", "t07", "t15"]
}
```

Keep passwords only in local/dummy data. Never log passwords or real tokens.

---

## mockapi.io setup

1. Visit mockapi.io and create a project.
2. Create a resource named **`titles`**.
3. Copy the `titles` array from `assets/data/dummy_data.json` into the mock resource.
4. In mockapi.io, verify the endpoint returns a JSON array.
5. Copy the project URL, for example:

```text
https://123456.mockapi.io
```

6. Add it in Settings as the base URL, or pass it at startup:

```powershell
flutter run -d windows --dart-define=MOCK_API_BASE_URL=https://123456.mockapi.io
```

The intended request is:

```text
GET https://123456.mockapi.io/titles
```

### Common mockapi.io data rules

- Do not delete `uid`; it is the app's stable identifier.
- Keep `genres` as a JSON array of strings.
- Keep `rating` as a number, not a string.
- Keep `seasons` and `runtime` as numbers or `null`.
- Keep booleans as `true` / `false`, not `"true"` / `"false"`.
- Add all new artwork paths as Flutter assets in `pubspec.yaml`.

---

## SQLite and SharedPreferences

### SQLite

SQLite stores durable app data:

```text
accounts
favorites
watchlist
```

Suggested tables:

```sql
CREATE TABLE accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL
);

CREATE TABLE favorites (
  account_id TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  PRIMARY KEY (account_id, title_uid)
);

CREATE TABLE watchlist (
  account_id TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  PRIMARY KEY (account_id, title_uid)
);
```

Desktop targets use `sqflite_common_ffi` plus SQLite FFI. Mobile targets use the standard `sqflite` plugin.

### SharedPreferences

SharedPreferences stores small settings:

| Key | Value |
|---|---|
| `theme_mode` | `light`, `dark`, or `system` |
| `catalog_source` | `local` or `remote` |
| `mock_api_base_url` | Mock API base URL |

Do not store passwords or auth tokens in SharedPreferences.

---

## Brand and theme rules

Use only these brand colors:

| Color | Hex | Main use |
|---|---|---|
| Navy | `#0F1C38` | Dark background, hero scrim, text on orange |
| Deep Teal | `#0B4352` | Cards, app bars, navigation surfaces |
| Teal | `#157A7A` | Primary brand, selections, online state |
| Orange | `#FA932C` | CTA, rating, favorite/watchlist, offline accent |

Neutral near-white (`#F5F8F9`) and white are used for text/surfaces. Opacity variants of the four brand colors are allowed.

Do not introduce seed colors or random Material swatches. Set an explicit `ColorScheme`.

### Theme guidance

- Dark: Navy background, Deep Teal surfaces, white/near-white text.
- Light: Near-white background, white cards, Navy text.
- Orange: primary action, selection accent, badges.
- Teal: focus ring, online status, primary navigation.

### Spacing

Use an 8-point base grid:

- 4 px for compact internal spacing.
- 8 px for small spacing.
- 12 px for default compact spacing.
- 16 px for page padding on phones.
- 24 px for tablet spacing.
- 32–48 px for laptop/desktop edges.

Minimum interactive target size: 44 × 44 logical pixels.

---

## Responsive behavior

Implemented breakpoints:

| Type | Width | Navigation | Typical grid columns |
|---|---|---|---|
| Mobile | `<600 px` | Bottom navigation | 2 |
| Tablet | `600–1023 px` | Collapsed navigation rail | 3 |
| Laptop | `1024–1439 px` | Extended navigation rail | 4 |
| Desktop | `≥1440 px` | Extended navigation rail | 5 |

Breakpoints live in:

```text
lib/core/responsive/responsive.dart
```

Use `context.isMobile`, `context.isTablet`, `context.isLaptop`, `context.isDesktop`, `context.horizontalPadding`, and `context.titleGridColumns` when building responsive UI.

Run at least these sizes:

- 390 × 844 — phone.
- 820 × 1180 — tablet.
- 1280 × 800 — laptop.
- 1920 × 1080 — desktop.

---

## Logging and offline indicator

The app uses the `logger` package.

### Logged data

- Dio request and response events.
- HTTP status code and endpoint.
- Dio error type and stack trace.
- SQLite failures.
- Account/auth failures.
- Catalog source fallback decisions.

### Never log

- Plain-text passwords.
- Real session tokens.
- Sensitive personal data.

### Offline indicator

The app header shows:

- Green-teal `Online` + cloud icon.
- Orange `Offline` + disconnected icon.

The status combines:

- Network interface detection.
- Real internet reachability checking.

If the app is offline, local JSON and SQLite remain usable.

---

## Testing

Run all tests:

```powershell
flutter test
```

Run one file:

```powershell
flutter test test/data/title_local_data_source_test.dart
```

### Test categories

| Test | Goal |
|---|---|
| `title_local_data_source_test.dart` | Verify all 20 titles deserialize |
| `collection_sqlite_test.dart` | Verify favorite/watchlist add/remove and duplicate-save behavior |
| `network_test.dart` | Verify Dio success/HTTP 500/timeout mapping |
| `responsive_test.dart` | Verify phone/tablet/laptop breakpoints |
| `widget_test.dart` | Verify app starts and renders |

### Testing philosophy

- A unit test checks one small behavior.
- A widget test checks what Flutter renders.
- Mock network adapters should not require the internet.
- Use isolated/in-memory SQLite databases.
- Keep test data local and predictable.

---

## Development commands

```powershell
# Download dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Analyze Dart/Flutter code
flutter analyze

# Run tests
flutter test

# Run Windows debug app
flutter run -d windows

# Build Windows release app
flutter build windows --release

# Build Android APK
flutter build apk --debug

# Generate Freezed and JSON files
dart run build_runner build

# Regenerate posters/backdrops/logo and JSON
tools\venv\Scripts\python.exe tools/generate_assets.py
```

The asset generator only uses the four brand colors and Pillow. If Python/Pillow is not installed:

```powershell
python -m pip install Pillow
python tools/generate_assets.py
```

---

## Adding a title or account

### Add a title

1. Open `tools/generate_assets.py`.
2. Add a new entry to `TITLES`.
3. Give it a unique `uid` such as `t21`.
4. Use stable `poster` and `backdrop` filenames.
5. Run:

```powershell
python tools/generate_assets.py
```

6. Run `flutter pub get` only if assets changed in `pubspec.yaml`.
7. Run:

```powershell
flutter analyze
flutter test
```

### Add an account

1. Add an entry to `SEED_ACCOUNTS` in `tools/generate_assets.py`.
2. Give it a unique ID.
3. Regenerate `dummy_data.json`.
4. Delete/recreate the SQLite database while testing a seed change.

Never use real email addresses or real passwords in committed dummy data.

---

## Common problems

### `flutter pub get` fails

Try:

```powershell
flutter clean
flutter pub get
```

Then verify internet access to pub.dev and no conflicting package constraints.

### Generated `.freezed.dart` or `.g.dart` is missing

Run:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

Check that the source file has the required `part` declarations.

### Poster or logo is not found

Verify:

- The file exists under `assets/posters` or `assets/backdrops`.
- `pubspec.yaml` includes the asset directory.
- `poster`/`backdrop` JSON paths match the actual filename.
- `flutter clean && flutter pub get` was run.

### SQLite errors on Windows/Linux

Ensure `sqflite_common_ffi` is initialized before opening the database:

```dart
sqfliteFfiInit();
databaseFactory = databaseFactoryFfi;
```

Check application documents directory permissions.

### mockapi.io returns HTML or 404

Verify:

- The resource is named `titles`.
- The base URL does not end with `/titles`.
- The endpoint has a valid JSON array.
- Your endpoint is public or accepts its configured authentication.

### Theme does not appear to change

Confirm `theme_mode` exists in SharedPreferences and `ThemeModeNotifier` updates `state`. Then run a hot restart or restart the app.

---

## Contributor rules

1. Use Dart formatting before committing:

```powershell
dart format lib test tools
```

2. Run `flutter analyze` with zero issues.
3. Run `flutter test` with every test passing.
4. Never put real backend credentials in source or assets.
5. Keep domain code independent of Flutter and HTTP/SQLite packages.
6. Put HTTP-specific code in data sources, not widgets.
7. Put database-specific code in data sources/repositories, not providers/widgets.
8. Put UI text and layout in presentation pages/widgets.
9. Use Freezed + JSON for every serialized model.
10. Use stable `uid` values for collection rows.
11. Use only the brand palette plus opacity/neutral near-white variants.
12. Use 44 px minimum tap targets.
13. Provide loading, error, empty, and retry states.
14. Add Semantics labels to icon-only controls.
15. Do not add web dependencies or platform code until web support is explicitly reopened.

### Dart naming conventions

- Files: `snake_case.dart`.
- Classes: `PascalCase`.
- Providers: `camelCaseProvider`.
- Constants: `lowerCamelCase` or `SCREAMING_CAPS` only for external protocols.
- Private UI widgets: `_PascalCase` or private feature names.

---

## Roadmap

- [x] Discover/search with genre filters.
- [x] Details with favorite/watchlist actions.
- [x] Favorites and Watchlist lists with remove and undo.
- [x] Slide transitions between navigation destinations.
- [ ] Complete registration, sign-in, profile, and sign-out.
- [ ] Complete Settings source switch and API URL testing.
- [ ] Add real connectivity stream to the Online/Offline badge.
- [ ] Add full Dio remote datasource and local fallback.
- [ ] Seed SQLite from the local JSON catalog/accounts.
- [ ] Add favorite/watchlist provider tests.
- [ ] Add network timeout/server parsing tests.
- [ ] Add desktop screenshots and platform-specific packaging guides.
- [ ] Replace demo auth with a real backend only after web/backend architecture is approved.
- [ ] Revisit web support later, once mobile/desktop are stable.

## License

Add a license only after deciding whether the project will be public or private.
