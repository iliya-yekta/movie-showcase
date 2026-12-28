# Movie Showcase

A modern, responsive Flutter movie & series showcase app built with **Clean Architecture + feature-first folders**, **Riverpod 3**, **Freezed + `json_serializable`**, **SQLite**, **Dio** (planned mockapi.io source), **SharedPreferences**, and **GoRouter**.

> **Current status:** Android, iOS, Windows, macOS, and Linux are the target platforms. Web is intentionally out of scope for now.
>
> **Implemented:** Home (hero + recommended strip + popular grid), Discover (search + genre chips), Details (poster/backdrop, cast, Favorite & Watchlist toggles), Favorites and Watchlist pages (remove + Undo, empty states), SQLite persistence, SharedPreferences theme switching (Light / Dark / System) in Settings, bottom navigation (phones) vs side rail (larger screens), and slide transitions between pages.
>
> **Next steps on the roadmap:** account registration/sign-in UI (seed account JSON and `accounts` SQLite table are ready), Settings data-source switch UI (local JSON vs mockapi.io), Dio `RemoteApiTitleDataSource`, and wiring live connectivity into the Online/Offline badge.

## Table of contents

1. [What this app does](#what-this-app-does)
2. [Quick start](#quick-start)
3. [Demo account](#demo-account)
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

- Browse popular and recommended movies and series on Home.
- Search by title or genre and filter by genre chips on Discover.
- Open Details for artwork, rating, year, runtime/seasons, cast, creator/director, and maturity rating.
- Add or remove a title from **Favorites** and **Watchlist**, saved locally in SQLite.
- Remove items from Favorites/Watchlist with an **Undo** snackbar action.
- Switch between **Light**, **Dark**, and **System** themes (saved in SharedPreferences).
- See a consistent Online / Offline badge widget in the Home app bar (live connectivity stream coming next).

Planned user features (data models and storage tables already prepared):

- Create and sign in to a local account (seed demo account is bundled in JSON).
- Switch between bundled JSON data and a mockapi.io endpoint from Settings.

### Beginner mental model

The codebase follows two ideas working together:

1. **Feature-first folders:** everything about one screen area (`home/`, `discover/`, `details/`, `collections/`, `account/`, `settings/`, `shell/`) lives together inside `lib/features/<name>/`, instead of scattering one feature across four global folders.
2. **Clean Architecture layers inside each feature:** inside each feature, code is grouped by responsibility into `domain/`, `data/`, and `presentation/`.

Think of the three layers this way:

| Layer | Plain-English question it answers | Examples in this repo |
|---|---|---|
| **Domain** (`domain/`) | *"What is this app and what are its rules?"* | `Title` entity (`isSeries`, `kindLabel`), `CatalogRepository` interface, `FilterTitles` search/genre rule |
| **Data** (`data/`) | *"Where does data come from and how is it formatted?"* | `TitleModel` (Freezed JSON), `LocalJsonTitleDataSource`, `CollectionLocalDataSource` (SQL), `CatalogRepositoryImpl` |
| **Presentation** (`presentation/`) | *"How does it look and how does it react?"* | Pages, small widgets, Riverpod providers, `ThemeModeNotifier` |

> **Golden rule:** dependencies point **inward**. Presentation talks to Domain interfaces; Data implements those Domain interfaces. Domain knows nothing about Flutter widgets, JSON keys, SQLite, or HTTP.

---

## Quick start

### 1. Install prerequisites

You need:

- Flutter **3.47.7 or later**.
- Dart **3.13.5 or later** (included with Flutter).
- Android Studio or VS Code with Flutter plugins for Android/iOS.
- Visual Studio (Desktop development with C++) on Windows, Xcode on macOS, or GTK/Clang tooling on Linux for desktop builds.

Check the installation:

```powershell
flutter doctor
flutter --version
```

### 2. Get packages

From the project root:

```powershell
flutter pub get
```

### 3. Generate Freezed and JSON files (if you edit models)

Models in `data/models/` (`title_model.dart`, `account_model.dart`) use `@freezed` and `json_serializable`, which generate:

- `*.freezed.dart` — `copyWith`, equality, hashCode, `toString`, mixins.
- `*.g.dart` — `fromJson` / `toJson` implementations.

After editing a model's fields, run:

```powershell
dart run build_runner build
```

> Never hand-edit `.freezed.dart` or `.g.dart` files — every build overwrites them. If you *rename or move* a model file, also delete its old `.freezed.dart` and `.g.dart` files from the old folder so no orphaned generated code remains.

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

macOS / Linux / iOS (macOS host required for iOS & macOS):

```powershell
flutter run -d macos
flutter run -d linux
flutter run -d ios
```

---

## Demo account

A seed account ships inside `assets/data/dummy_data.json` (and can be loaded with `AccountLocalDataSource`):

- **ID:** `acc-1`
- **Email:** `demo@movies.com`
- **Password:** `demo1234`
- **Sample favorites / watchlist in seed JSON:** `["t01", "t05", "t09"]` and `["t03", "t07", "t15"]`

**Important today:**

- Sign-in UI is **not implemented yet**. Until then, Favorites and Watchlist are saved under the guest profile ID **`local-guest`** (`localGuestAccountId` in `collection_kind.dart`).
- The SQLite `accounts` table already exists (with a `UNIQUE` email constraint) and is tested.
- This demo password is for local testing only — never use real passwords or treat this scheme as production authentication.

---

## Project architecture

### Big picture: dependencies point inward

```text
lib/main.dart
   │  (creates ProviderScope + MovieShowcaseApp)
   ▼
lib/app/  ──────────────────── Composition Root
   │  MaterialApp.router, ThemeData, GoRouter, route paths, tab slide container.
   │  This is the ONE place outside features that imports feature pages (to wire URLs).
   ▼
lib/features/<name>/presentation/
   │  Pages, widgets, Riverpod providers.
   │  Widgets call Domain interfaces / Riverpod actions — never SQL, JSON, or Dio.
   ▼
lib/features/<name>/domain/
   │  Pure Dart: Entities, Repository interfaces, Use cases (business rules).
   │  NO imports of Flutter, Riverpod, sqflite, dio, or json_serializable here.
   ▲  (implements the Domain repository interface)
   │
lib/features/<name>/data/
   │  Freezed Models (extends Entity), DataSources (JSON / SQL / future Dio), RepositoryImpl.
   ▼
lib/core/                       Shared technical infrastructure
   Database, SharedPreferences wrapper, logger, typed AppFailure, theme, responsive helpers.
   NEVER imports from lib/features/ or lib/app/.

lib/shared/                     Shared UI widgets reused by 2+ features
   TitleCard, SectionHeader, ConnectivityBadge.
```

### Layer contract (what belongs where, and what may be imported)

| Folder | Contains | Allowed to import | Must NOT import |
|---|---|---|---|
| `domain/entities/` | Plain Dart classes (`Title`, `Account`) and value enums (`CollectionKind`) | Pure Dart (`dart:core`) | Flutter, Riverpod, Freezed annotations, `json_serializable`, SQLite, Dio |
| `domain/repositories/` | Abstract `interface class` contracts (`CatalogRepository`, `CollectionRepository`) | Domain entities, Dart core types | `data/` implementations, SQLite, Dio, Flutter widgets |
| `domain/usecases/` | Pure business rules (`FilterTitles`) | Domain entities & other domain files | Flutter widgets, Riverpod, SQL, JSON |
| `data/models/` | Freezed DTOs extending Domain entities (`TitleModel extends Title`) | `freezed_annotation`, Domain entity, own `part` files | UI widgets, providers, Riverpod |
| `data/datasources/` | Raw reading/writing: asset JSON, SQLite SQL, (future) Dio HTTP | Flutter services (`rootBundle`), `sqflite`, `dio`, models, `core/error`, `core/logging` | Pages, widgets, presentation providers |
| `data/repositories/` | `*RepositoryImpl implements *Repository` — delegates to datasources, catches & logs errors, throws `AppFailure` | Datasource contracts, Domain repository + entities, `AppFailure`, `AppLogger` | Pages, widgets, `ScaffoldMessenger` |
| `presentation/pages/` & `widgets/` | Layout, buttons, animations, showing `AsyncValue` states, SnackBars | `domain/` (entities, kinds, use cases via providers), own feature's providers, `shared/widgets/`, `core/` theme & responsive, `app/router/route_paths.dart` | `data/` datasources, `data/repositories/*_impl.dart`, SQL strings, `jsonDecode`, Dio, another feature's pages/widgets |
| `presentation/providers/` | Riverpod providers and **dependency wiring** (binding interfaces to implementations) | Own feature's `domain/` + `data/` (for wiring only), other features' public providers (only for shared catalog/collections), `core/providers` | Pages or widgets (avoid circular UI coupling) |
| `lib/core/` | Reusable infrastructure (DB setup, `AppColors`, `AppTheme`, `SettingsService`, `AppLogger`, `AppFailure`, `responsive.dart`) | Flutter/Dart SDK and third-party utility packages | Anything inside `features/`, `app/`, or `shared/` |
| `lib/shared/` | Widgets used by multiple features (`TitleCard`, `SectionHeader`, `ConnectivityBadge`) | Flutter, `core/`, public Domain entities of `catalog`, `RoutePaths` | Feature-specific providers or pages |
| `lib/app/` | `MovieShowcaseApp`, GoRouter table, `RoutePaths`, `AnimatedBranchContainer` | Everything — this is the composition root | Nothing outside normal Dart/Flutter rules |

> **Where does new data-source wiring live?**
> `catalog_providers.dart` and `collection_providers.dart` are the **dependency-injection points**. They are the *only* presentation files that import `*_impl.dart` and concrete data sources — and they immediately expose them to the app as Domain interface types (`Provider<CatalogRepository>` and `Provider<CollectionRepository>`). That is why tests can swap a single provider override and test the whole chain without touching SQLite or files.

### Why Entity in Domain + Freezed Model in Data?

We keep pure Domain entities clean and still avoid manual field-by-field mapping:

- `features/catalog/domain/entities/title.dart` defines `class Title` — plain Dart `final` fields and `const` constructor, plus domain rules like:
  - `bool get isSeries => type == 'series';`
  - `String get kindLabel => isSeries ? 'SERIES' : 'MOVIE';`
  - `String get creatorRoleLabel => isSeries ? 'Creator' : 'Director';`
- `features/catalog/data/models/title_model.dart` defines `@freezed abstract class TitleModel extends Title with _$TitleModel`.

Because **`TitleModel` extends `Title`**, every `TitleModel` *is already a* `Title`. No `toEntity()` mapper with 20 lines of field copying is needed!

Note the private constructor in `title_model.dart`:

```dart
const TitleModel._({
  required super.uid,
  required super.title,
  // ... forwards every field to Title's constructor ...
});
```

Freezed's generated subclass calls `super._(...)`; forwarding `super.field` passes all values up to `Title`'s constructor so Dart's required-parameter rules are satisfied. (Don't delete `._` when extending an entity — Freezed's generator expects it.)

> **Heads-up — Flutter also has a widget named `Title`!**
> `package:flutter/material.dart` exports a `Title` widget. In UI files that use our movie/series `Title` entity, write:
>
> ```dart
> import 'package:flutter/material.dart' hide Title;
> ```
>
> This hides Flutter's `Title` widget and keeps `Title` referring to our entity.

### Two real end-to-end flows (trace these in the code!)

#### Flow 1 — Opening Home and seeing 20 titles from JSON

1. **`lib/app/app.dart`** creates `MaterialApp.router` using `appRouterProvider` (`lib/app/router/app_router.dart`). `/home` builds `HomePage`.
2. **`lib/features/home/presentation/pages/home_page.dart`** watches `catalogProvider`, `popularTitlesProvider`, and `recommendedTitlesProvider` via `ref.watch(...)`.
3. **`catalogProvider`** (`features/catalog/presentation/providers/catalog_providers.dart`) is a `FutureProvider<List<Title>>` that calls `ref.watch(catalogRepositoryProvider).getTitles()`.
4. **`catalogRepositoryProvider`** returns `CatalogRepositoryImpl` typed as the Domain interface `CatalogRepository` — constructed with `titleDataSourceProvider`.
5. **`titleDataSourceProvider`** currently returns `LocalJsonTitleDataSource` (bundled JSON). Later, returning a Dio-based `RemoteApiTitleDataSource` here automatically re-fetches the catalog without editing Home, Discover, or Details!
6. **`LocalJsonTitleDataSource.loadTitles()`** (`features/catalog/data/datasources/local_json_title_data_source.dart`) reads `AssetPaths.dummyCatalogJson` with `rootBundle`, `jsonDecode`s it, and parses each element of `root['titles']` into `TitleModel.fromJson(...)`. Any failure is logged and rethrown as `ParsingFailure`.
7. **`HomePage`** handles `AsyncValue.when(loading, error, data)` and renders `HeroBanner`, a horizontal `TitleCard` strip, and a responsive `SliverGrid` of `TitleCard`s.

#### Flow 2 — Tapping "Add to Favorites" on Details

1. **`DetailsInfoSection`** (`features/details/presentation/widgets/details_info_section.dart`) is a pure presentational widget — it just invokes its `onFavorite` callback passed down from `DetailsPage`.
2. **`DetailsPage`** (`features/details/presentation/pages/details_page.dart`) calls `ref.read(collectionActionsProvider).toggle(CollectionKind.favorite, uid)` inside `try`-safe async code, checks `if (!context.mounted) return;`, and shows a `SnackBar` using `kind.addedMessage` / `kind.removedMessage`.
3. **`CollectionActions.toggle`** (`features/collections/presentation/providers/collection_providers.dart`) calls `_repository.toggle(kind, uid)` on the **`CollectionRepository` Domain interface**, then calls `_ref.invalidate(collectionIdsProvider(kind))`.
4. **`CollectionRepositoryImpl.toggle`** (`features/collections/data/repositories/collection_repository_impl.dart`) wraps the work in `_guard('toggle', ...)` — catching any low-level error, logging it via `AppLogger` with context, and throwing `StorageFailure`. Inside `_guard`, it checks `contains`, then calls datasource `remove` or `add` and returns `true` (now added) or `false` (now removed).
5. **`CollectionLocalDataSource`** (`features/collections/data/datasources/collection_local_data_source.dart`) translates `CollectionKind.favorite` → SQL table `'favorites'` and inserts/deletes with `where: 'account_id = ? AND title_uid = ?'` (`account_id` = `local-guest` for now). Insert uses `ConflictAlgorithm.ignore` so rapid double-taps never crash on duplicate rows.
6. **UI refreshes automatically** because `collectionIdsProvider(kind)` was invalidated: both the Favorite button on Details and the Favorites tab re-run `getIds` from SQLite and rebuild.

### Why Feature-First + Clean Architecture?

- **Finding code is obvious:** "Where is genre filtering?" → `features/discover/`. No hunting through global `models/`, `services/`, `blocs/`, and `pages/` folders.
- **Layers stay honest:** because each feature has its own `domain/`, `data/`, and `presentation/`, you can literally open the folder and see whether a feature has business rules, where its data comes from, and what its screens look like.
- **Small shared backbone (`catalog`) instead of copy-paste:** Home, Discover, Details, Favorites, and Watchlist all display `Title` cards and read the catalog. They share `features/catalog/domain/` and `features/catalog/presentation/providers/catalog_providers.dart` rather than duplicating JSON loading in four places.
- **Favorites + Watchlist share one implementation:** both use `CollectionKind` (`favorite` or `watchlist`), one repository, one datasource, one `CollectionPage`, and one family provider `collectionIdsProvider(kind)`. Labels and icons differ via the `CollectionKindUi` extension (`collection_kind_ui.dart`), not duplicated pages.

### How to add a new feature (5-step checklist)

1. **Create the folder skeleton** under `lib/features/<feature_name>/`:
   - `domain/entities/`, `domain/repositories/` (and `domain/usecases/` if there are real rules).
   - `data/models/` (Freezed), `data/datasources/`, `data/repositories/` (`*_impl.dart`).
   - `presentation/pages/`, `presentation/widgets/`, `presentation/providers/`.
2. **Start in Domain:** write the pure entity/entities and `abstract interface class` repository describing what the app needs. Add pure use cases only for real logic worth testing alone (don't create one-line pass-through wrapper classes for every `.where` filter).
3. **Build Data:** create Freezed model(s) extending the entity (remember `const MyModel._({required super.field...});`), a datasource for JSON/SQL/Dio, and `*RepositoryImpl` implementing the Domain interface with logging + `AppFailure` translation. Run `dart run build_runner build` if you added Freezed models.
4. **Build Presentation:** create `providers/<feature>_providers.dart` to wire repository implementation → Domain interface type → UI-facing providers/actions. Build small `StatelessWidget` widgets and keep `*Page` files short and declarative.
5. **Connect routes & tests:** register routes in `lib/app/router/app_router.dart` using constants in `RoutePaths` (`route_paths.dart`), add tests under `test/features/<feature_name>/...` mirroring `lib/`, and run `dart format lib test`, `flutter analyze`, and `flutter test`.

---

## Folder guide

This tree matches the actual repository structure:

```text
lib/
  main.dart                                 Entry point — ProviderScope(MovieShowcaseApp)

  app/                                      Composition root (wires everything together)
    app.dart                                Root MaterialApp.router, theme, startup theme restore + DB warm-up
    router/
      app_router.dart                       GoRouter StatefulShellRoute + full-screen slide routes
      route_paths.dart                      RoutePaths constants & RoutePaths.details(uid) — no magic strings
      animated_branch_container.dart        Keeps tabs alive with Offstage/TickerMode + horizontal slide

  core/                                     Technical infrastructure (imports NO feature code)
    constants/asset_paths.dart              AssetPaths.appLogo, AssetPaths.dummyCatalogJson
    database/app_database.dart              SQLite open + FFI desktop init + schema v2 (accounts, favorites, watchlist)
    error/app_failure.dart                  sealed AppFailure (implements Exception) + typed subclasses
    logging/app_logger.dart                 Wrapper around the `logger` package
    providers/core_providers.dart           Logger, database, SharedPreferences, SettingsService providers
    responsive/responsive.dart              Breakpoints, ResponsiveContext extension, ResponsiveContent/Layout
    storage/settings_service.dart           Typed keys/methods over SharedPreferences
    theme/app_colors.dart                   Strict brand palette (only allowed color constants)
    theme/app_theme.dart                    Light/dark Material 3 ThemeData built from AppColors

  shared/                                   UI shared by 2+ features
    widgets/
      title_card.dart                       Poster card with rating pill + MOVIE/SERIES badge (uses Title)
      connectivity_badge.dart               Online / Offline pill with tooltip and Semantics label
      section_header.dart                   Orange accent bar + section title

  features/
    catalog/                                Shared backbone for movies/series (used by Home/Discover/Details/Collections)
      domain/
        entities/title.dart                 Pure Dart Title entity (+ isSeries, kindLabel, creatorRoleLabel)
        repositories/catalog_repository.dart  abstract interface: getTitles(), getByUid(uid)
      data/
        models/title_model.dart             @freezed TitleModel extends Title (+ .freezed.dart, .g.dart)
        datasources/
          title_data_source.dart            abstract interface TitleDataSource { loadTitles() }
          local_json_title_data_source.dart  Reads titles from assets/data/dummy_data.json
        repositories/
          catalog_repository_impl.dart      CatalogRepositoryImpl implements CatalogRepository
      presentation/
        providers/catalog_providers.dart    DI wiring (titleDataSourceProvider, catalogRepositoryProvider) + catalogProvider

    home/
      presentation/
        pages/home_page.dart                Home tab (app bar + slivers composed from providers)
        providers/home_providers.dart       popularTitlesProvider, recommendedTitlesProvider
        widgets/hero_banner.dart            Hero banner with working "View details" navigation

    discover/
      domain/
        usecases/filter_titles.dart         Pure FilterTitles rule (search + genre chip) + availableGenres
      presentation/
        pages/discover_page.dart            Discover tab (search + chips + filtered grid + result count)
        providers/discover_providers.dart   searchQueryProvider, selectedGenreProvider, filteredCatalogProvider
        widgets/
          discover_search_field.dart        Search TextField + working Clear (✕) button synced with controller
          genre_chip_list.dart              Horizontal ChoiceChip genre filter row

    details/
      presentation/
        pages/details_page.dart             Coordinates catalog + collection state and Favorite/Watchlist actions
        widgets/
          details_backdrop_header.dart      SliverAppBar with backdrop, gradient, kind badge, title & metadata
          details_info_section.dart         Genres, tagline, synopsis, Favorite/Watchlist buttons, metadata rows
          metadata_row.dart                 Label/value row for the "About this title" table

    collections/                            Favorites + Watchlist together (one ruleset, two kinds)
      domain/
        entities/collection_kind.dart       enum CollectionKind { favorite, watchlist } + localGuestAccountId
        repositories/collection_repository.dart  abstract interface (getIds, contains, add, remove, toggle)
      data/
        datasources/collection_local_data_source.dart  ALL SQLite queries for favorites/watchlist live here
        repositories/collection_repository_impl.dart   Implements CollectionRepository + StorageFailure + logging
      presentation/
        collection_kind_ui.dart             CollectionKindUi extension: title, icons, empty text, snackbar messages
        pages/collection_page.dart          Shared page for Favorites and Watchlist (grid, remove, Undo, retry)
        providers/collection_providers.dart collectionIdsProvider.family(kind) + collectionActionsProvider
        widgets/
          removable_title_card.dart         TitleCard + circular remove (✕) button
          empty_collection_view.dart        Friendly empty state with "Explore titles" shortcut

    account/
      domain/entities/account.dart          Pure Dart Account entity
      data/
        models/account_model.dart           @freezed AccountModel extends Account (+ generated files)
        datasources/account_local_data_source.dart  Reads `accounts` seed array from dummy_data.json
      presentation/pages/account_page.dart  Account tab placeholder (guest status + Settings button)

    settings/
      presentation/
        pages/settings_page.dart            Settings page (working Light/Dark/System switch + data-source info)
        providers/theme_mode_provider.dart  ThemeModeNotifier (loads & persists theme via SharedPreferences)

    shell/                                  App navigation frame
      presentation/
        pages/shell_page.dart               Bottom NavigationBar (phones) vs NavigationRail (tablets/desktops)
        widgets/app_destinations.dart       ONE list of 5 AppDestinations feeding both Bar and Rail

test/                                       Mirrors lib/ folder structure (see Section 13 for the full map)
assets/
  data/dummy_data.json                      20-title catalog + seed account array
  images/logo.png                           App logo
  posters/<uid>.png                         Local portrait artwork
  backdrops/<uid>.png                       Local widescreen artwork

tools/
  generate_assets.py                        Poster/backdrop/logo/dummy_data.json generator (Python + Pillow)

android/ ios/ macos/ linux/ windows/         Platform runners (do not reorganize these by hand)
```

---

## Data sources

The catalog is designed for two data modes behind one `TitleDataSource` interface:

| Mode | Implementation | Internet needed? | Status |
|---|---|---:|---|
| Local | `LocalJsonTitleDataSource` (`assets/data/dummy_data.json` via `rootBundle`) | No | **Active now** |
| Remote | `RemoteApiTitleDataSource` (Dio → mockapi.io) — *to be added* | Yes | Planned |

How the switch will work (this is Clean Architecture paying off):

1. Create `RemoteApiTitleDataSource implements TitleDataSource` inside `features/catalog/data/datasources/`. Use `Dio` to `GET <baseUrl>/titles`, map each JSON map to `TitleModel.fromJson`, and convert `DioException` into `NetworkFailure` (timeout/connection error) or `ServerFailure` (HTTP 4xx/5xx), logging details via `AppLogger`.
2. In `catalog_providers.dart`, make `titleDataSourceProvider` watch a saved `catalog_source` setting and return either `LocalJsonTitleDataSource` or `RemoteApiTitleDataSource`.
3. **Nothing else changes** in `CatalogRepositoryImpl`, `catalogProvider`, `FilterTitles`, or any page/widget — Riverpod sees `titleDataSourceProvider` changed, `catalogRepositoryProvider` and `catalogProvider` rebuild automatically.

`SettingsService` (`core/storage/settings_service.dart`) already has `catalog_source` and `mock_api_base_url` getters/setters ready for the Settings toggle UI.

---

## Dummy JSON format

File:

```text
assets/data/dummy_data.json
```

Top-level keys:

- `"titles"`: array of 20 movie/series objects → parsed by `LocalJsonTitleDataSource` and `AccountLocalDataSource` reads `"accounts"` separately.
- `"accounts"`: array of seed account objects → parsed by `AccountLocalDataSource` into `AccountModel` (which extends `Account`).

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
| `uid` | String | Stable ID used everywhere (routing, `Title.uid`, SQLite `title_uid`). Never use mockapi's auto-increment `id` as our `uid`. |
| `title` | String | Human-readable title. |
| `type` | `'movie'` or `'series'` | Raw type. In code prefer `title.isSeries` and `title.kindLabel` over raw string checks. |
| `year` | Number | Release year. |
| `releaseDate` | String | ISO date: `YYYY-MM-DD`. |
| `rating` | Number | Rating from 0–10 (`double` in Dart). |
| `voteCount` | Number | Number of ratings (`int` in Dart). |
| `runtime` | Number or `null` | Movie runtime in minutes. |
| `seasons` | Number or `null` | Series season count. |
| `genres` | String array | Used by filter chips and search. |
| `tagline` | String | Short tagline on Details. |
| `overview` | String | Main synopsis. |
| `poster` | String | Bundled poster asset path. |
| `backdrop` | String | Bundled backdrop asset path. |
| `cast` | String array | Actor names. |
| `creator` | String | Director (movie) or creator (series). |
| `maturity` | String | Label such as `PG-13`, `TV-MA`, or `G`. |
| `isPopular` | Boolean | Shows in Home's Popular grid. |
| `isRecommended` | Boolean | Shows in Home's Recommended strip (and hero when non-empty). |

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

Keep passwords only in local/dummy data. Never log passwords or tokens. (Note: live per-user favorites/watchlist are stored in SQLite keyed by `account_id`, not read from the JSON `favoriteIds` arrays — those arrays are seed/demo data.)

---

## mockapi.io setup

1. Visit mockapi.io and create a project.
2. Create a resource named **`titles`**.
3. Add entries matching the JSON fields above (or paste items from the `"titles"` array of `dummy_data.json`).
4. Verify `GET https://<project-id>.mockapi.io/titles` returns a JSON **array**.
5. Keep your base URL like `https://<project-id>.mockapi.io` (without `/titles` at the end).

Once `RemoteApiTitleDataSource` and the Settings source switch are implemented, you'll be able to set this base URL in Settings (persisted via `SettingsService.setBaseUrl`), or pass it at startup via `--dart-define=MOCK_API_BASE_URL=...`.

### Common mockapi.io data rules

- Keep our `uid` field (`"t01"`, `"t02"`, …) on every item — mockapi adds its own numeric `id`, which we do not use for routing or SQLite.
- Keep `genres` and `cast` as JSON arrays of strings (mockapi's "array" column type can return strings — store them as plain string arrays or convert in the remote datasource).
- Keep `rating` a number (not `"8.7"`), and `year`/`voteCount` integers.
- Keep `seasons` and `runtime` numbers or `null`.
- Keep booleans (`isPopular`, `isRecommended`) as real booleans `true` / `false`.
- Artwork URLs/paths: bundled asset paths (`assets/posters/...`) work offline; if you later use `https://...` URLs from mockapi, switch card/header images to `Image.network` with an `errorBuilder` fallback inside the shared image widget (single place to update).

---

## SQLite and SharedPreferences

### SQLite (`core/database/app_database.dart` + `collection_local_data_source.dart`)

Schema version: **2**. Tables created by `AppDatabase.createSchema` (all use `IF NOT EXISTS`, so re-running it — including from `onUpgrade` — never wipes existing rows):

```sql
CREATE TABLE IF NOT EXISTS accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS favorites (
  account_id TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  PRIMARY KEY (account_id, title_uid)
);

CREATE TABLE IF NOT EXISTS watchlist (
  account_id TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  PRIMARY KEY (account_id, title_uid)
);
-- Plus indexes on favorites(account_id) and watchlist(account_id)
```

Key behaviors explained in code comments:

- **`PRIMARY KEY (account_id, title_uid)`:** the same account cannot save the same title twice, and different accounts have completely separate lists.
- **`ConflictAlgorithm.ignore` on insert:** rapid double-taps or repeated `add` calls never throw unique-constraint crashes.
- **Platform split:** Android/iOS use native `sqflite`; Windows/macOS/Linux call `sqfliteFfiInit()` and set `databaseFactory = databaseFactoryFfi` via `sqflite_common_ffi`.
- **Future column changes:** adding a *new column* to an existing table requires an explicit `ALTER TABLE` migration in `onUpgrade` (incrementing `version` in `openDatabase`) — `CREATE TABLE IF NOT EXISTS` alone won't alter an existing table.

### SharedPreferences (`core/storage/settings_service.dart`)

SharedPreferences stores small settings via `SettingsService`:

| Key constant | Stored string | Meaning |
|---|---|---|
| `SettingsService.themeKey` (`'theme_mode'`) | `'light'`, `'dark'`, or `'system'` | Theme mode (active now via `ThemeModeNotifier`) |
| `SettingsService.sourceKey` (`'catalog_source'`) | `'local'` or `'remote'` | Catalog source (prepared for Settings switch) |
| `SettingsService.baseUrlKey` (`'mock_api_base_url'`) | URL string | Mock API base URL (prepared for Settings field) |

`ThemeModeNotifier` (in `features/settings/presentation/providers/theme_mode_provider.dart`) converts between those strings and Flutter's `ThemeMode` enum — `SettingsService` itself stays pure Dart/string-based so it doesn't depend on Material widgets.

Do not store passwords or auth tokens in SharedPreferences.

---

## Brand and theme rules

Use only these colors (`lib/core/theme/app_colors.dart`):

| Token | Hex | Main use |
|---|---|---|
| `AppColors.teal` | `#157A7A` | Primary brand, focus borders, selected chips, online state |
| `AppColors.deepTeal` | `#0B4352` | Dark surfaces, cards, navigation bars, snackbars |
| `AppColors.navy` | `#0F1C38` | Dark background, hero/backdrop scrim (via `withValues(alpha: ...)`), text on orange |
| `AppColors.orange` | `#FA932C` | Primary CTA buttons, rating star, MOVIE/SERIES badges, selected tab icons |

Neutrals allowed: `AppColors.nearWhite` (`#F5F8F9`), `AppColors.white` (`#FFFFFF`), `AppColors.mutedLight`, `AppColors.mutedDark`, plus `withValues(alpha: ...)` variants of brand colors.

**Rules:**
- Never hardcode hex literals like `Color(0x22...)` inside pages — use `AppColors.navy.withValues(alpha: .13)` (Details uses this exact pattern).
- `AppTheme` builds an explicit `ColorScheme` (not `ColorScheme.fromSeed`) so Material 3 never introduces random purple/blue defaults.

### Spacing & touch targets

- Use an 8-point base grid: 4, 8, 12, 16, 24, 32, 48 px.
- Horizontal page padding comes from `context.horizontalPadding` (16 on phones, 24 tablet, 32 laptop, 48 desktop).
- Minimum interactive target size: **44 × 44 logical pixels**.

---

## Responsive behavior

Breakpoints live in `lib/core/responsive/responsive.dart`:

| Type | Width | Navigation (`ShellPage`) | Grid columns (`context.titleGridColumns`) |
|---|---|---|---|
| Mobile (`isMobile`) | `< 600 px` | Bottom `NavigationBar` | 2 |
| Tablet (`isTablet`) | `600–1023 px` | Collapsed `NavigationRail` | 3 (widths ≥ 760) |
| Laptop (`isLaptop`) | `1024–1439 px` | Extended `NavigationRail` | 4 (widths ≥ 1120) |
| Desktop (`isDesktop`) | `≥ 1440 px` | Extended `NavigationRail` | 4 (up to 1480), then 5 |

`titleGridColumns` uses slightly tighter width thresholds (`760`, `1120`, `1480`) than the `Breakpoints` constants (`600`, `1024`, `1440`) so cards stay nicely proportioned — both are documented and tested in `responsive.dart` / `responsive_test.dart`.

Convenience helpers on `BuildContext`: `context.width`, `context.height`, `context.deviceType`, `context.isMobile` / `isTablet` / `isLaptop` / `isDesktop`, `context.horizontalPadding`, `context.spacing`, `context.contentMaxWidth`, `context.titleGridColumns`, `context.usesBottomNavigation`.

Good sizes to test manually:

- `390 × 844` — phone
- `820 × 1180` — tablet
- `1280 × 800` — laptop
- `1920 × 1080` — desktop

---

## Logging and offline indicator

### Logging (`core/logging/app_logger.dart`)

`AppLogger` wraps `package:logger` (`PrettyPrinter` with short method stacks and timestamps). It is exposed via `appLoggerProvider` in `core/providers/core_providers.dart`.

Already wired into:
- `MovieShowcaseApp` startup failures (theme restore, database warm-up).
- `LocalJsonTitleDataSource` and `AccountLocalDataSource` asset read/JSON parse errors.
- `CatalogRepositoryImpl` unexpected errors and `CollectionRepositoryImpl._guard` SQLite failures (with context maps like `{'operation': 'toggle', 'collection': 'favorite'}`).

Log **what failed + context** (endpoint, asset path, table/collection, status code), never plain-text passwords or tokens.

### Offline indicator (`lib/shared/widgets/connectivity_badge.dart`)

`ConnectivityBadge(online: ...)` renders:
- Teal `Online` with cloud-done icon when `online: true`.
- Orange `Offline` with wifi-off icon when `online: false`.

Currently `HomePage` passes `online: true` as a placeholder. `connectivity_plus` and `internet_connection_checker_plus` are already in `pubspec.yaml` — the next step is a `connectivityProvider` (combining network interface status with real reachability checks) watched by `HomePage` to pass the live boolean in. Local JSON and SQLite work offline either way.

---

## Testing

Run all tests (currently **42 tests**):

```powershell
flutter test
```

Run a single test file:

```powershell
flutter test test/features/collections/data/collection_repository_test.dart
```

### Test structure (mirrors `lib/`)

```text
test/
  widget_test.dart                                  Full app smoke test: Home render, bottom-nav slide to Discover,
                                                    search typing, and Clear (✕) resetting TextField + results

  core/
    database/app_database_schema_test.dart          Unique account email, composite PK on favorites/watchlist,
                                                    createSchema idempotency (no data loss on upgrade)
    network/network_test.dart                       Dio 200 / HTTP 500 ServerFailure / timeout NetworkFailure mapping
    responsive/responsive_test.dart                 Breakpoints + phone/tablet/laptop/desktop grid & nav rules

  features/
    account/data/
      account_local_data_source_test.dart           Seed accounts parse, missing array -> [], bad JSON -> ParsingFailure
    catalog/
      data/
        local_json_title_data_source_test.dart      20 titles load, domain getters (kindLabel/isSeries), JSON round-trip,
                                                    malformed JSON / missing asset -> ParsingFailure
        repositories/catalog_repository_impl_test.dart  Fake TitleDataSource tests: repo works with any source,
                                                        getByUid hit/miss, AppFailure passthrough, error wrapping
      presentation/
        catalog_providers_test.dart                 ProviderContainer with fake TitleDataSource -> catalogProvider
                                                    and Discover filteredCatalogProvider react to state changes
    collections/
      data/collection_repository_test.dart          Real SQLite (in-memory FFI) add/remove/toggle, favorite vs watchlist
                                                    isolation, per-account isolation, idempotent add, StorageFailure
      presentation/collection_providers_test.dart   Fake CollectionRepository + ProviderContainer: family provider
                                                    refresh on toggle/remove/add (Undo) without SQLite
    details/presentation/
      details_page_test.dart                        Widget test: Favorite & Watchlist buttons toggle labels, snackbars,
                                                    and repository state independently
    discover/domain/
      filter_titles_test.dart                       Pure domain tests for FilterTitles (no Flutter/Riverpod needed)
```

### Testing philosophy

- **Domain tests are pure Dart:** `FilterTitles` and entities are tested with plain `Title(...)` objects — fast and zero mocking.
- **Repository tests prove abstraction:** `catalog_repository_impl_test.dart` passes a fake `TitleDataSource` — demonstrating why interface-based Clean Architecture makes testing easy.
- **No real network or disk DB in tests:** Dio uses a fake `HttpClientAdapter`; SQLite uses `sqflite_common_ffi` in-memory databases (`inMemoryDatabasePath`); Riverpod tests override repository/datasource providers.
- **Logger output during error tests is expected:** tests that deliberately close a database or feed malformed JSON cause `AppLogger` to print its pretty error block — those tests **pass** when they verify the right `AppFailure` is thrown.

---

## Development commands

PowerShell note: Windows PowerShell 5.1 does **not** support `&&` between commands. Run commands on separate lines, or chain with `if ($LASTEXITCODE -eq 0) { ... }`.

```powershell
# Download dependencies
flutter pub get

# Format all hand-written Dart files
dart format lib test

# Analyze (must report 0 issues)
flutter analyze

# Run all tests
flutter test

# Regenerate Freezed + JSON files after editing models
dart run build_runner build

# Run Windows debug app
flutter run -d windows

# Build Windows debug / release executables
flutter build windows --debug
flutter build windows --release

# Build Android debug APK
flutter build apk --debug

# Regenerate posters/backdrops/logo/dummy_data.json (requires Python + Pillow)
python tools/generate_assets.py
```

---

## Adding a title or account

### Add a title

1. Open `tools/generate_assets.py` and add a new entry to `TITLES`.
2. Give it a unique `uid` (e.g. `t21`) and matching `poster` / `backdrop` paths.
3. Regenerate assets and JSON:

   ```powershell
   python tools/generate_assets.py
   ```

4. Run `dart format lib test`, `flutter analyze`, and `flutter test` (update the title-count assertion in `local_json_title_data_source_test.dart` and `widget_test.dart` if the total count changed from 20).
5. Want a new genre chip too? Add the genre string to `FilterTitles.availableGenres` in `features/discover/domain/usecases/filter_titles.dart` (the current chip list intentionally matches the original 10 chips: All, Action, Adventure, Animation, Comedy, Drama, Fantasy, Mystery, Sci-Fi, Thriller).

### Add a seed account

1. Add an entry to `SEED_ACCOUNTS` in `tools/generate_assets.py` with a unique `id` and unique fake `email`.
2. Regenerate `dummy_data.json` with `python tools/generate_assets.py`.
3. Never put real email addresses or real passwords in committed dummy data.

---

## Common problems

### `Target of URI doesn't exist` or `Undefined name _$...` on models

You added or edited a Freezed model without regenerating its part files. Run:

```powershell
dart run build_runner build
```

If you moved a model to a different folder, also delete its old `.freezed.dart` and `.g.dart` files from the old folder.

### `'Title' is defined in both flutter/material.dart and title.dart` (ambiguous import)

Flutter Material has its own `Title` widget. In UI files using our movie/series entity, import:

```dart
import 'package:flutter/material.dart' hide Title;
```

### Poster or logo is not found in a widget test

If a test supplies fake `Title` objects and renders real `Image.asset`, set `poster: 'assets/posters/t01.png'` and `backdrop: 'assets/backdrops/t01.png'` (real bundled assets). Passing the default `''` path throws "Unable to load asset".

### SQLite errors on Windows/Linux

Desktop requires `sqfliteFfiInit()` and `databaseFactory = databaseFactoryFfi` before `openDatabase` (`AppDatabase.initialize()` handles this in the app; `setUpAll` does it in tests). Also check documents-directory permissions and always `await database.close()` in test `tearDown`.

### mockapi.io returns HTML or 404 (for the upcoming remote datasource)

Verify the resource is named `titles`, the base URL does **not** already end in `/titles`, and the response body is a JSON array (not an HTML error page).

### `ref.read` vs `ref.watch` confusion

- `ref.watch(provider)` inside `build`: subscribes the widget/provider and rebuilds it when `provider` changes. **Use this for UI and for chaining providers** (like `catalogProvider` watching `catalogRepositoryProvider` so switching data sources refreshes the catalog).
- `ref.read(provider)` inside button callbacks: reads once without subscribing. Use for calling actions (`collectionActionsProvider`) or reading notifiers.

### Theme does not change immediately

`ThemeModeNotifier` lives in `features/settings/presentation/providers/theme_mode_provider.dart`. Settings page watches `themeModeProvider` and calls `.set(...)` on its notifier, which updates state immediately then saves to SharedPreferences. Changes at startup load via `load()` in `MovieShowcaseApp` — hot reload preserves state, hot restart re-runs startup loading.

---

## Contributor rules

### Architecture & import rules (the non-negotiables)

1. **Dependencies point inward:** Presentation → Domain ← Data. Never invert that arrow.
2. **`domain/` is pure Dart:** no Flutter widgets, no `package:flutter/...`, no Riverpod, no Freezed annotations, no `json_serializable`, no `sqflite`, no `dio` inside any `domain/` file.
3. **`core/` never imports features or app:** shared infrastructure must stay reusable and dependency-free from features.
4. **Pages and widgets never import `data/` or write SQL / `jsonDecode` / `Dio`:** they read Riverpod providers and call Domain-facing actions. Only `presentation/providers/*_providers.dart` files wire concrete `*Impl` / datasource classes to Domain interfaces.
5. **Feature isolation:** a feature's `pages/` and `widgets/` never import another feature's `pages/` or `widgets/`. Approved cross-feature sharing only:
   - `catalog` domain entities and `catalog_providers.dart` (shared `Title` catalog for Home, Discover, Details, Collections).
   - `collections` domain `CollectionKind` + collection providers/UI helpers needed by Details' Favorite/Watchlist buttons.
   - Put widgets used by 3+ unrelated areas in `lib/shared/widgets/` (like `TitleCard`).
6. **Domain interfaces, not concrete implementations, in return types:** providers expose `Provider<CatalogRepository>` and `Provider<CollectionRepository>` — callers depend on abstractions, tests override one provider with a fake.
7. **Entity + Freezed Model pattern:** Domain entities are plain classes with domain getters; Freezed models live in `data/models/` and `extends` their entity, with the `const MyModel._({... super fields ...});` forwarding constructor. Do not put `fromJson`/`toJson` on Domain entities.
8. **Business rules live in Domain when they are real rules:** filtering (`FilterTitles`), labels (`kindLabel`, `creatorRoleLabel`), and collection rules belong in domain. Trivial one-line UI filters (like `popularTitlesProvider`) can stay in presentation providers with a clear doc comment — avoid useless pass-through use-case classes.

### Coding & readability conventions

9. **Format and analyze before every commit:**

   ```powershell
   dart format lib test
   flutter analyze
   flutter test
   ```

   All three must pass (`flutter analyze` must report **No issues found!**).

10. **Package imports over deep relative chains:** inside `lib/` and `test/`, write `import 'package:movie_showcase/...';` rather than `../../../data/...` — moving a file won't silently break relative chains. The only relative imports allowed are `part 'my_model.freezed.dart';` / `part 'my_model.g.dart';` beside their model.

11. **Small widget classes over `_buildX()` methods:** extract `StatelessWidget` classes (public for cross-file reuse, `_Private` in the same file for tiny internal pieces) with `const` constructors. They give clearer names in Flutter DevTools, narrower rebuild scopes, and `const` compile-time optimization.

12. **Riverpod 3 style:**
    - State that changes over time → `NotifierProvider<...Notifier, T>` (e.g. `ThemeModeNotifier`, `SearchQueryNotifier`).
    - Async loads → `FutureProvider` + `.when(loading:, error:, data:)` (or `AsyncValue.whenData` to transform).
    - Parameterized reads → `FutureProvider.family` (like `collectionIdsProvider(kind)`) instead of copy-pasted per-kind providers.
    - Use `.value` on `AsyncValue` (Riverpod 3 replaces `valueOrNull`), and keep `ref.watch` on upstream providers inside providers so dependencies re-run automatically.

13. **Error handling & safety:**
    - Throw `AppFailure` subclasses (`NetworkFailure`, `ServerFailure`, `ParsingFailure`, `StorageFailure`) from data layers after logging with `AppLogger.error(...)`.
    - Preserve stack traces with `Error.throwWithStackTrace(...)` when rethrowing a translated failure.
    - After any `await` in a widget method, check `if (!context.mounted) return;` before touching `context`, `Navigator`, `ScaffoldMessenger`, or `setState`.
    - Prefer `context.canPop() ? context.pop() : context.go(RoutePaths.home)` for back buttons on pages that may be deep-linked.

14. **No magic strings or raw hex colors:**
    - Navigate with `RoutePaths.details(title.uid)`, `context.go(RoutePaths.discover)`, etc. — add new route constants to `RoutePaths` (`lib/app/router/route_paths.dart`).
    - Asset paths for chrome/branding go in `AssetPaths` (poster/backdrop paths on titles come from `Title.poster` / `Title.backdrop`).
    - Colors come strictly from `AppColors` (plus `withValues(alpha: ...)` variants and white/near-white). Never write `Color(0x...)` in pages.

### Comment style rules (comments that teach, not noise)

15. **File header doc comment on every hand-written Dart file** (right at the top; use `library;` after it if dartdoc warns about a dangling library comment):

    ```dart
    /// Layer: Data (Repository implementation)
    /// Purpose: Implements CatalogRepository using a TitleDataSource (JSON now, Dio later).
    /// Why it exists: Keeps data-source details and error translation out of UI code.
    library;
    ```

16. **`///` doc comments on every public class, interface, repository method, entity getter, and Riverpod provider.** Explain *purpose and where it's used*, not what syntax already says:

    - Good: `/// Family provider: one cached Set<String> per CollectionKind...`
    - Noise: `/// This class is a StatelessWidget.`

17. **Inline `//` comments only for non-obvious "why" moments.** Always leave brief `//` explanations next to tricky Flutter/Dart/SQLite mechanics, for example:
    - Why `Offstage` + `TickerMode` + `IgnorePointer` wrap hidden tabs.
    - Why `ConflictAlgorithm.ignore` is used on SQLite inserts.
    - Why `CREATE TABLE IF NOT EXISTS` is safe in `onUpgrade`.
    - Why `import 'package:flutter/material.dart' hide Title;` appears in a file.
    - Why `CollectionActions` Undo calls `add` rather than `toggle`.

18. **Never edit generated files** (`*.freezed.dart`, `*.g.dart`). Change the `@freezed` source file and re-run `dart run build_runner build`.

### Accessibility, UI, and scope rules

19. Keep minimum tap targets at **44 × 44 px**; give icon-only buttons a `tooltip` (and `Semantics` labels where helpful, like `TitleCard` and `ConnectivityBadge`).
20. Provide `loading`, `error` (with retry where appropriate), `empty`, and populated states for screens backed by async data.
21. Use stable `uid` strings for `Title` and `account_id + title_uid` composite keys for collection rows.
22. Do not add web dependencies or platform-specific web code — supported platforms are Android, iOS, Windows, macOS, and Linux.
23. Never commit real credentials, tokens, or personal passwords.

### Dart naming conventions

- Files and folders: `snake_case` (`collection_kind_ui.dart`, `filter_titles_test.dart`).
- Classes, enums, extensions: `PascalCase` (`CatalogRepositoryImpl`, `CollectionKindUi`).
- Repository interfaces vs implementations: Domain `CatalogRepository` in `domain/repositories/` → Data `CatalogRepositoryImpl` in `data/repositories/`; datasource interface `TitleDataSource` vs `LocalJsonTitleDataSource` (name says **where** the data comes from!).
- Providers: `camelCaseProvider` (`catalogProvider`, `collectionIdsProvider`, `themeModeProvider`).
- Constants: `lowerCamelCase` (`breakpoints` static fields, `localGuestAccountId`) inside `abstract final class` holders.

### Git workflow for this repository

- Backup/work-in-progress branch: **`DEV`** (`https://github.com/iliya-yekta/movie-showcase.git`, branch `DEV`).
- Do **not** commit work-in-progress directly to `main`. `main` is updated by merging `DEV` only when the app reaches a stable milestone.
- Use clear commit messages describing the change (e.g. `refactor: apply feature-first clean architecture`, `feat: add local account sign-in`).

---

## Roadmap

- [x] Feature-first + Clean Architecture folder structure with documented layers.
- [x] Discover search with genre filters (pure `FilterTitles` domain use case).
- [x] Details with favorite/watchlist toggles and snackbars.
- [x] Favorites and Watchlist lists with remove, Undo, and empty states.
- [x] Slide transitions between tabs and pushed pages.
- [x] Light/dark/system theme switching persisted in SharedPreferences.
- [x] Favorite/watchlist repository, Riverpod provider, and widget tests.
- [x] Network timeout / HTTP 500 `AppFailure` mapping tests and Freezed/JSON tests.
- [ ] Complete registration, sign-in, profile, and sign-out using SQLite `accounts` + seed accounts.
- [ ] Add `RemoteApiTitleDataSource` (Dio) and Settings switch between local JSON and mockapi.io, plus base URL field.
- [ ] Add real connectivity stream (`connectivity_plus` + reachability) driving `ConnectivityBadge` and offline fallback.
- [ ] Seed SQLite from local JSON accounts for offline login.
- [ ] Add desktop screenshots and platform-specific packaging guides.
- [ ] Revisit web support later, once mobile/desktop features are stable.

## License

This project is licensed under the MIT License — see the `LICENSE` file in the repository root.
