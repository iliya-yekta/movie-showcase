# Movie Showcase

A responsive Flutter movie & series showcase built with **Clean Architecture + feature-first folders**, **Riverpod 3**, **pure use cases**, **`RepositoryMixin`**, **Freezed + `json_serializable`**, **Dio → mockapi.io**, **SQLite** (for saved lists only), **SharedPreferences**, and **GoRouter**.

> **Platforms:** Android, iOS, Windows, macOS, and Linux. Web is intentionally out of scope.
>
> **Data rule in one sentence:** titles/catalog and accounts live **only on mockapi.io** (internet required to discover or search new titles); Favorites and Watchlist are saved **locally in SQLite first** (with a pending-sync outbox) and mirrored to mockapi.io when online.

## Table of contents

1. [What this app does](#what-this-app-does)
2. [Data ownership rules](#data-ownership-rules)
3. [Quick start](#quick-start)
4. [mockapi.io setup](#mockapiio-setup)
5. [Project architecture](#project-architecture)
6. [Two end-to-end flows](#two-end-to-end-flows)
7. [Folder guide](#folder-guide)
8. [SQLite and SharedPreferences](#sqlite-and-sharedpreferences)
9. [Connectivity, offline UX, and sync](#connectivity-offline-ux-and-sync)
10. [Brand and theme rules](#brand-and-theme-rules)
11. [Responsive behavior](#responsive-behavior)
12. [Logging and error handling](#logging-and-error-handling)
13. [Testing](#testing)
14. [Development commands](#development-commands)
15. [Adding a title or account](#adding-a-title-or-account)
16. [Common problems](#common-problems)
17. [Contributor rules](#contributor-rules)
18. [Roadmap](#roadmap)

---

## What this app does

- **Home:** hero banner, recommended strip, and responsive popular grid — loaded from the remote catalog.
- **Discover:** search by title/genre plus genre chips, all against the remote catalog.
- **Details:** poster/backdrop, cast, creator/director, rating, runtime/seasons, and Favorite & Watchlist toggles.
- **Favorites / Watchlist:** saved on-device in SQLite (readable offline via a non-sensitive `title_json` snapshot), removed with an **Undo** snackbar, and mirrored to mockapi.io in the background.
- **Account:** remote-only sign-in and registration; the signed-in session lives in memory only. Offline, account details are hidden and a friendly offline message is shown.
- **Settings:** Light / Dark / System theme, mockapi.io base URL, pending-sync count, and manual **Sync now**.

---

## Data ownership rules

These rules are architectural invariants — do not break them:

| Data | Remote (mockapi.io) | Local SQLite | Local SharedPreferences | Notes |
|---|---|---|---|---|
| **Titles / catalog** | ✅ `/titles` | ❌ Never | ❌ Never | Discovery and search need internet. No `titles` table and no local JSON datasource. |
| **Accounts & credentials** | ✅ `/accounts` | ❌ Never (v3 drops `accounts`) | ❌ Never | Passwords are never stored on device, never logged, and never shown after sign-in. |
| **Favorites / Watchlist** | ✅ `/favorites`, `/watchlist` | ✅ `favorites`, `watchlist` | ❌ Never | Local writes are authoritative while offline; queued operations sync on reconnect. |
| **Pending sync queue** | — | ✅ `pending_sync` | — | Ordered add/remove outbox; populated in the same SQLite transaction as the local change. |
| **Theme & server URL** | — | — | ✅ `theme_mode`, `mock_api_base_url` | Non-sensitive preferences only. |

When offline:
- Home, Discover, and Details show a friendly `OfflineView` instead of raw network errors.
- Favorites and Watchlist still open and display saved titles using their local `title_json` snapshots.
- Adding/removing a saved title succeeds locally and queues an operation in `pending_sync`.

---

## Quick start

### 1. Prerequisites

- Flutter **3.47.7+** / Dart **3.13.5+** (included).
- Android Studio or VS Code with Flutter plugins for Android/iOS.
- Visual Studio (Desktop development with C++) on Windows, Xcode on macOS, or GTK/Clang tooling on Linux for desktop builds.

```powershell
flutter doctor
flutter --version
```

### 2. Install packages

```powershell
flutter pub get
```

### 3. Generate Freezed / JSON files (only when editing models)

Models in `data/models/` (`title_model.dart`, `account_model.dart`) use `@freezed` and `json_serializable`:

- `*.freezed.dart` — `copyWith`, equality, `hashCode`, `toString`.
- `*.g.dart` — `fromJson` / `toJson`.

```powershell
dart run build_runner build
```

> Never hand-edit generated `*.freezed.dart` or `*.g.dart` files. If you move a model, delete its old generated files from the old folder.

### 4. Configure the server and run

Open **Settings** on first launch and enter your mockapi.io base URL (for example `https://<project-id>.mockapi.io`), then tap **Save address**. Until a URL is saved, remote datasources throw a friendly `NetworkFailure` instead of issuing invalid requests.

```powershell
flutter run -d windows
flutter run -d <android-device-id>
flutter run -d macos
flutter run -d linux
flutter run -d ios
```

Desktop SQLite uses `sqflite_common_ffi` (`AppDatabase.initialize()`), so no extra setup is needed beyond Flutter's desktop prerequisites.

---

## mockapi.io setup

Create a project on [mockapi.io](https://mockapi.io) with **four resources**:

| Resource | Example JSON | Used by |
|---|---|---|
| `titles` | Entries from the `"titles"` array in `assets/data/dummy_data.json` (20 titles) | `RemoteApiTitleDataSource` (`GET /titles`) |
| `accounts` | Entries from the `"accounts"` array in `assets/data/dummy_data.json` | `RemoteAccountDataSource` (`GET /accounts?email=…`, `POST /accounts`) |
| `favorites` | `{"accountId": "local-guest", "titleUid": "t01", "titleJson": "{...}"}` | `RemoteCollectionDataSource` |
| `watchlist` | Same shape as `favorites` | `RemoteCollectionDataSource` |

Seed demo account in `assets/data/dummy_data.json` (for testing only — never use real credentials):

- **ID:** `acc-1`
- **Email:** `demo@movies.com`
- **Password:** `demo1234`

While signed out, local Favorites/Watchlist use the guest ID **`local-guest`** (`localGuestAccountId` in `collection_kind.dart`); signing in scopes them to the signed-in `account.id`.

### mockapi.io data rules

- Keep the stable string `uid` (`"t01"`, `"t02"`, …) on every title. mockapi's auto-increment `id` is never used for routing or local keys.
- `genres` and `cast` must be JSON arrays of strings; `rating` a number; `year`/`voteCount` integers; `runtime`/`seasons` numbers or `null`; `isPopular`/`isRecommended` real booleans.
- Poster/backdrop can be bundled asset paths (`assets/posters/t01.png`, `assets/backdrops/t01.png`) if you seed `dummy_data.json` into mockapi. For `https://...` artwork URLs, introduce a shared image widget with `Image.network` + `errorBuilder` in one place.
- The base URL must **not** end in `/titles` — datasources append `/titles`, `/accounts`, `/favorites`, `/watchlist` themselves.
- Remote collection sync looks up rows by `?accountId=…&titleUid=…` before POST/PATCH/DELETE, so retries are idempotent and never create duplicates.

---

## Project architecture

### The use-case bridge

Presentation never knows how a repository works. Every feature follows one direction of dependency:

```text
Widget / Page
   │  watches providers, calls command actions
   ▼
Riverpod Provider  ──── (DI wiring point: only place naming concrete data/ classes)
   │  calls a pure use case
   ▼
Use Case (pure Dart, domain/usecases/)
   │  depends on an abstract interface
   ▼
Repository interface (domain/repositories/)
   ▲  implemented by
   │
Repository implementation (data/repositories/, with RepositoryMixin)
   │  calls a datasource, logs & translates errors to AppFailure
   ▼
DataSource (data/datasources/ — Dio HTTP or SQLite)
```

```text
lib/main.dart                       ProviderScope(MovieShowcaseApp)
   ▼
lib/app/                            Composition root: MaterialApp.router, theme,
                                    GoRouter, startup restore + sync listener
   ▼
lib/features/<name>/presentation/   Pages, widgets, providers (DI + UI state)
   ▼
lib/features/<name>/domain/         Entities, repository interfaces, use cases
   ▲                                (Pure Dart — no Flutter, Riverpod, Dio, SQL)
   │
lib/features/<name>/data/           Freezed models, datasources, repository impls
   ▼
lib/core/                           Shared infrastructure (never imports features)
lib/shared/                         Widgets reused by 2+ features
```

| Layer | Contains | May import | Must NOT import |
|---|---|---|---|
| `domain/entities/` | Plain Dart entities (`Title`, `Account`, `CollectionItem`) and enums | Dart core | Flutter, Riverpod, Freezed, JSON annotations, SQL, Dio |
| `domain/repositories/` | `abstract interface class` contracts | Domain entities | `data/` implementations, SQL, Dio, Flutter |
| `domain/usecases/` | Pure business rules (`GetCatalogUseCase`, `ToggleCollectionItemUseCase`, `SyncCollectionUseCase`, ...) | Domain entities & interfaces | Flutter, Riverpod, SQL, Dio, JSON |
| `data/models/` | Freezed DTOs extending domain entities | `freezed_annotation`, domain entity, generated `part` files | Widgets, providers |
| `data/datasources/` | Raw HTTP (Dio) or SQLite reads/writes | Models, `core/network`, `core/error`, `core/logging` | Pages, widgets, providers |
| `data/repositories/` | Repository implementations using `RepositoryMixin` | Datasources, domain interfaces, `AppFailure`, `AppLogger` | Widgets, `ScaffoldMessenger` |
| `presentation/providers/` | UI state + **dependency wiring** | Own `domain/` + `data/` (wiring only), other features' public providers, `core/providers` | Pages, widgets |
| `presentation/pages/` & `widgets/` | Layout, `AsyncValue` states, SnackBars | Providers, `domain/` types, `shared/widgets/`, `core/` | `data/` implementations, SQL, JSON, Dio |
| `lib/core/` | Database, connectivity, Dio mapper, `RepositoryMixin`, `AppFailure`, theme, responsive | Flutter/Dart SDK, third-party packages | `features/`, `app/`, `shared/` |
| `lib/shared/` | `TitleCard`, `ConnectivityBadge`, `OfflineView`, `SectionHeader` | Flutter, `core/`, public `title` entity, `RoutePaths` | Feature providers or pages |
| `lib/app/` | Composition root | Everything (composition only) | — |

### Why `RepositoryMixin`?

Every data repository mixes in `RepositoryMixin` (`lib/core/repositories/repository_mixin.dart`) so error handling is written once:

```dart
Future<R> guard<R>(
  String operation,
  Future<R> Function() action, {
  Map<String, Object?>? context,
  AppFailure Function(Object error, StackTrace stackTrace)? translate,
}) async { ... }
```

- Already-typed `AppFailure`s pass through unchanged.
- Unexpected errors are logged with operation/table/endpoint context and rethrown as a translated `AppFailure` (default `StorageFailure`, or `ParsingFailure`/`ServerFailure` for remote repositories) with the original stack trace via `Error.throwWithStackTrace`.
- Each repository declares `AppLogger? get logger;` (mixins cannot declare constructors).

### Why split `title`, `catalog`, and `collections`?

- **`features/title/`** owns the single-title concept: `Title` entity, `TitleModel`, `TitleDataSource`, `RemoteApiTitleDataSource`, `TitleRepository`, `RemoteTitleRepository`, `GetTitleByUidUseCase`, `titleByUidProvider`. `TitleCard` stays in `shared/widgets/`.
- **`features/catalog/`** owns only the remote full-catalog list: `CatalogRepository.getTitles()`, `RemoteCatalogRepository`, `GetCatalogUseCase`, `catalogProvider`. It consumes `TitleDataSource` and `Title` from `features/title/`.
- **`features/collections/`** owns Favorites/Watchlist local + remote sync.

This split keeps the catalog from growing into a grab-bag and avoids circular imports (`catalog` depends on `title`, never the reverse).

### Entity + Freezed Model pattern

`features/title/domain/entities/title.dart` defines a pure `Title` entity with domain getters (`isSeries`, `kindLabel`, `creatorRoleLabel`). `features/title/data/models/title_model.dart` declares `@freezed abstract class TitleModel extends Title with _$TitleModel` with a private forwarding constructor `const TitleModel._({required super.uid, ...});`. Because `TitleModel` extends `Title`, no field-by-field `toEntity()` mapper is needed.

> Flutter also exports a `Title` widget. In UI files using our entity, write `import 'package:flutter/material.dart' hide Title;`.

---

## Two end-to-end flows

### Flow 1 — Opening Home (remote catalog)

1. `HomePage` watches `catalogProvider` (`features/catalog/presentation/providers/catalog_providers.dart`).
2. `catalogProvider` calls `GetCatalogUseCase` → `CatalogRepository` interface → `RemoteCatalogRepository` (with `RepositoryMixin`).
3. `RemoteCatalogRepository` calls `titleDataSourceProvider` (`features/title/presentation/providers/title_providers.dart`), which wires `RemoteApiTitleDataSource` to `GET <baseUrl>/titles`.
4. `TitleModel.fromJson` parses each row; `dioProvider` timeouts and HTTP errors are mapped by `mapDioFailure` into `NetworkFailure` / `ServerFailure`.
5. `HomePage` renders `AsyncValue.when(loading:, error:, data:)` — offline shows `OfflineView` with a retry action. Nothing is written to SQLite.

### Flow 2 — Tapping "Add to Favorites" (local first, remote mirror)

1. `DetailsPage` calls `ref.read(collectionActionsProvider).toggleItem(CollectionKind.favorite, title)`.
2. `CollectionActions` calls `ToggleCollectionItemUseCase` → `CollectionRepository` → `CollectionRepositoryImpl` (`RepositoryMixin.guard`).
3. `CollectionLocalDataSource.add` inserts `(account_id, title_uid, title_json, updated_at)` into `favorites` **and** inserts an `add` row into `pending_sync` in one SQLite transaction.
4. `CollectionActions` invalidates `collectionIdsProvider(kind)`, `collectionItemsProvider(kind)`, and `pendingSyncCountProvider` so the button and Favorites tab refresh immediately — even offline.
5. `CollectionSyncActions.syncNow()` (single-flight) checks `ConnectivityService.isOnline()`. If online, `SyncCollectionUseCase` drains `pending_sync` in order via `RemoteCollectionRepository` → `RemoteCollectionDataSource` (idempotent POST/PATCH/DELETE), then calls `markSynced` to remove each completed operation. On failure, the queue stays intact for the next attempt.
6. `collectionSyncListenerProvider` (started in `MovieShowcaseApp.initState`) watches `isOnlineProvider` and auto-flushes on reconnect. Settings also offers **Sync now**.

---

## Folder guide

```text
lib/
  main.dart                                  Entry point — ProviderScope(MovieShowcaseApp)

  app/
    app.dart                                 Root MaterialApp.router, theme restore,
                                              database warm-up, collection sync listener
    router/
      app_router.dart                        GoRouter StatefulShellRoute + slide routes
      route_paths.dart                       RoutePaths constants & RoutePaths.details(uid)
      animated_branch_container.dart         Keeps tabs alive with Offstage/TickerMode + slide

  core/
    connectivity/connectivity_service.dart   Interface + reachability probe, 400 ms debounce,
                                              cancellable watch() stream
    constants/asset_paths.dart               AssetPaths.appLogo, dummyCatalogJson
    database/app_database.dart               SQLite v3: favorites, watchlist, pending_sync
    error/app_failure.dart                   sealed AppFailure + 5 typed subclasses
    logging/app_logger.dart                  Wrapper around package:logger
    network/dio_failure_mapper.dart           DioException → NetworkFailure / ServerFailure
    providers/core_providers.dart             Logger, DB, prefs, Dio, connectivity providers
    repositories/repository_mixin.dart        Shared guard(), logging, failure translation
    responsive/responsive.dart                Breakpoints + BuildContext helpers
    storage/settings_service.dart            Typed keys for theme_mode + mock_api_base_url
    theme/app_colors.dart                     Strict brand palette
    theme/app_theme.dart                      Light/dark Material 3 ThemeData

  shared/widgets/
    title_card.dart                          Poster card with rating + MOVIE/SERIES badge
    connectivity_badge.dart                  Live Online / Offline pill
    offline_view.dart                        Friendly offline state with retry
    section_header.dart                      Orange accent bar + section title

  features/
    title/                                   Single-title concept (owned by this feature)
      domain/entities/title.dart             Pure Title entity + getters
      domain/repositories/title_repository.dart
      domain/usecases/get_title_by_uid.dart
      data/datasources/title_data_source.dart      Abstract TitleDataSource
      data/datasources/remote_api_title_data_source.dart  Dio GET /titles
      data/models/title_model.dart                @freezed TitleModel extends Title
      data/repositories/remote_title_repository.dart
      presentation/providers/title_providers.dart  DI + titleByUidProvider

    catalog/                                 Remote full-catalog list only
      domain/repositories/catalog_repository.dart  getTitles()
      domain/usecases/get_catalog.dart
      data/repositories/remote_catalog_repository.dart
      presentation/providers/catalog_providers.dart DI + catalogProvider

    home/
      presentation/pages/home_page.dart
      presentation/providers/home_providers.dart
      presentation/widgets/hero_banner.dart

    discover/
      domain/usecases/filter_titles.dart      Pure search + genre rule, availableGenres
      presentation/pages/discover_page.dart
      presentation/providers/discover_providers.dart
      presentation/widgets/discover_search_field.dart
      presentation/widgets/genre_chip_list.dart

    details/
      presentation/pages/details_page.dart
      presentation/widgets/details_backdrop_header.dart
      presentation/widgets/details_info_section.dart
      presentation/widgets/metadata_row.dart

    collections/                             Favorites + Watchlist (local + remote mirror)
      domain/entities/collection_kind.dart   CollectionKind + localGuestAccountId
      domain/entities/collection_item.dart   { title, kind } with snapshot
      domain/entities/pending_sync_operation.dart
      domain/repositories/collection_repository.dart       Local interface
      domain/repositories/remote_collection_repository.dart Remote mirror interface
      domain/usecases/                       get_collection_ids, get_collection_items,
                                              add, remove, toggle, sync_collection
      data/datasources/collection_local_data_source.dart   All SQLite collection queries
      data/datasources/remote_collection_data_source.dart  Idempotent Dio push
      data/repositories/collection_repository_impl.dart
      data/repositories/remote_collection_repository_impl.dart
      presentation/collection_kind_ui.dart
      presentation/pages/collection_page.dart
      presentation/providers/collection_providers.dart     DI + use cases + actions
      presentation/providers/collection_sync_provider.dart Reconnect sync listener
      presentation/widgets/removable_title_card.dart
      presentation/widgets/empty_collection_view.dart

    account/                                 Remote-only auth
      domain/entities/account.dart
      domain/repositories/account_repository.dart
      domain/usecases/sign_in.dart, register_account.dart
      data/models/account_model.dart          @freezed AccountModel extends Account
      data/datasources/remote_account_data_source.dart
      data/repositories/account_repository_impl.dart
      presentation/pages/account_page.dart    Auth form, profile, offline hiding
      presentation/providers/account_providers.dart  DI + in-memory accountSessionProvider

    settings/
      presentation/pages/settings_page.dart  Theme, base URL, pending sync, Sync now
      presentation/providers/mock_api_provider.dart
      presentation/providers/theme_mode_provider.dart

    shell/
      presentation/pages/shell_page.dart
      presentation/widgets/app_destinations.dart

test/                                        Mirrors lib/ (19 test files, 66 tests)
assets/
  data/dummy_data.json                       20-title + 1-seed-account reference payload
  images/logo.png
  posters/<uid>.png
  backdrops/<uid>.png

tools/generate_assets.py                     Poster/backdrop/logo/dummy_data.json generator
android/ ios/ macos/ linux/ windows/          Platform runners
```

`assets/data/dummy_data.json` is bundled as the **reference/seed payload** for mockapi.io and for local poster/backdrop artwork paths; the running app loads titles and accounts from the configured mockapi.io URL, not from this file.

---

## SQLite and SharedPreferences

### SQLite (`core/database/app_database.dart`, schema v3)

Only three tables exist:

```sql
CREATE TABLE IF NOT EXISTS favorites (
  account_id TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  title_json TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (account_id, title_uid)
);

CREATE TABLE IF NOT EXISTS watchlist (
  account_id TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  title_json TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (account_id, title_uid)
);

CREATE TABLE IF NOT EXISTS pending_sync (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  account_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  operation TEXT NOT NULL,
  title_uid TEXT NOT NULL,
  title_json TEXT NOT NULL DEFAULT '',
  created_at INTEGER NOT NULL
);
-- Plus indexes on favorites(account_id), watchlist(account_id), pending_sync(account_id)
```

- `PRIMARY KEY (account_id, title_uid)` keeps one row per title per account; inserts use `ConflictAlgorithm.ignore` for double-tap safety.
- `title_json` holds a **non-sensitive** serialized `Title` snapshot so saved lists render offline without a local catalog table. Legacy rows without a snapshot load with `title == null` instead of crashing.
- `pending_sync` is an ordered outbox; local add/remove and outbox insert share one SQLite transaction.
- **v2 → v3 migration** (`migrateToV3`) preserves saved IDs, adds `title_json`/`updated_at` via `ALTER TABLE`, and drops the old local `accounts` table so passwords no longer live on device. All schema statements use `IF NOT EXISTS` so `createSchema` is safe on both `onCreate` and `onUpgrade`.
- Android/iOS use native `sqflite`; desktop calls `sqfliteFfiInit()` and sets `databaseFactory = databaseFactoryFfi`.

### SharedPreferences (`core/storage/settings_service.dart`)

| Key | Values | Meaning |
|---|---|---|
| `theme_mode` | `light`, `dark`, `system` | Theme mode (`ThemeModeNotifier`) |
| `mock_api_base_url` | URL string | mockapi.io base URL (`MockApiBaseUrlNotifier`) |

Passwords, account details, and the catalog are **never** stored in SharedPreferences.

---

## Connectivity, offline UX, and sync

`ConnectivityService` (`core/connectivity/connectivity_service.dart`) requires both a non-`none` interface (`connectivity_plus`) **and** real reachability (`internet_connection_checker_plus`). Any plugin error degrades to `false` (offline) and is logged. `watch()` emits an initial probe and re-probes after a 400 ms debounce using an explicit subscription + `onCancel` so cancelling never hangs on a never-closing platform stream.

`isOnlineProvider` (`StreamProvider<bool>`) drives `ConnectivityBadge`, `OfflineView` on Home/Discover/Details/Account, the Settings **Sync now** button, and `collectionSyncListenerProvider`. Tests override `isOnlineProvider` / `connectivityServiceProvider` instead of calling platform plugins.

---

## Brand and theme rules

Use only these colors (`lib/core/theme/app_colors.dart`):

| Token | Hex | Main use |
|---|---|---|
| `AppColors.teal` | `#157A7A` | Primary brand, focus borders, selected chips, online state |
| `AppColors.deepTeal` | `#0B4352` | Dark surfaces, cards, navigation bars, snackbars |
| `AppColors.navy` | `#0F1C38` | Dark background, scrims, text on orange |
| `AppColors.orange` | `#FA932C` | Primary CTAs, rating star, MOVIE/SERIES badge, selected tab icon |

Neutrals allowed: `AppColors.nearWhite` (`#F5F8F9`), `AppColors.white`, `AppColors.mutedLight`, `AppColors.mutedDark`, and `withValues(alpha: ...)` variants of brand colors.

- Never hardcode hex literals in pages — use `AppColors.navy.withValues(alpha: .13)` etc.
- `AppTheme` builds an explicit `ColorScheme` (never `ColorScheme.fromSeed`) so no random Material 3 seed colors appear.
- 8-point spacing grid; horizontal padding via `context.horizontalPadding`; minimum tap target **44 × 44 px**.

---

## Responsive behavior

Breakpoints in `lib/core/responsive/responsive.dart`:

| Type | Width | Navigation (`ShellPage`) | Grid columns |
|---|---|---|---|
| Mobile | `< 600 px` | Bottom `NavigationBar` | 2 |
| Tablet | `600–1023 px` | Collapsed `NavigationRail` | 3 (≥ 760 px) |
| Laptop | `1024–1439 px` | Extended `NavigationRail` | 4 (≥ 1120 px) |
| Desktop | `≥ 1440 px` | Extended `NavigationRail` | 4 (up to 1480 px), then 5 |

Helpers on `BuildContext`: `width`, `height`, `deviceType`, `isMobile` / `isTablet` / `isLaptop` / `isDesktop`, `horizontalPadding`, `spacing`, `contentMaxWidth`, `titleGridColumns`, `usesBottomNavigation`.

Manual test sizes: `390 × 844`, `820 × 1180`, `1280 × 800`, `1920 × 1080`.

---

## Logging and error handling

- `AppLogger` wraps `package:logger` (pretty printer, short stacks, timestamps) and is provided via `appLoggerProvider`.
- `mapDioFailure` translates `DioException` into `NetworkFailure` (connection/timeout/certificate) or `ServerFailure` (HTTP 4xx/5xx). Datasources log endpoint + failure type; `RepositoryMixin.guard` logs unexpected errors with operation/table/endpoint context.
- `sealed class AppFailure` has five subclasses: `NetworkFailure`, `ServerFailure`, `ParsingFailure`, `StorageFailure`, `AuthenticationFailure`. UI catches typed failures and shows friendly messages.
- **Never log passwords, tokens, or personal data.**

---

## Testing

Run all **66 tests**:

```powershell
flutter test
```

Run one file:

```powershell
flutter test test/widget_test.dart
```

```text
test/
  widget_test.dart                                  Full app: online Home/nav/search + offline
                                                    saved lists & hidden account details
  helpers/
    fake_dio_adapter.dart                            In-memory Dio HttpClientAdapter
    in_memory_collection_repository.dart             Fake CollectionRepository for widget tests
  core/
    connectivity/connectivity_service_test.dart       Probe, degraded failure, debounced watch + cancel
    database/app_database_schema_test.dart           v3 tables, snapshots, outbox, v2→v3 migration
    network/network_test.dart                        Dio 200 / 500 / timeout → AppFailure
    repositories/repository_mixin_test.dart          AppFailure passthrough, translation, custom mapper
    responsive/responsive_test.dart                  Breakpoints, nav & grid column rules
  features/
    account/data/repositories/account_repository_impl_test.dart
    account/domain/usecases/sign_in_test.dart        Sign-in + registration validation
    catalog/data/repositories/remote_catalog_repository_test.dart
    catalog/domain/usecases/get_catalog_test.dart
    catalog/presentation/catalog_providers_test.dart
    collections/data/collection_repository_test.dart Real in-memory FFI SQLite, sync queue, isolation
    collections/data/remote_collection_data_source_test.dart  Idempotent POST/PATCH/DELETE
    collections/domain/usecases/sync_collection_test.dart     Ordered drain, stop on first failure
    collections/presentation/collection_providers_test.dart   Family providers + Undo
    details/presentation/details_page_test.dart      Favorite/Watchlist UI + offline view
    discover/domain/filter_titles_test.dart          Pure search/genre rules
    title/data/remote_api_title_data_source_test.dart
    title/domain/usecases/get_title_by_uid_test.dart
```

- **Domain and use-case tests are pure Dart** — plain objects, no Flutter bindings.
- **No real network or disk DB in tests:** Dio uses `FakeDioAdapter`; SQLite uses `sqflite_common_ffi` in-memory databases; widget/provider tests override `collectionRepositoryProvider` (or datasource providers) and `isOnlineProvider`.
- Initialize `SharedPreferences` / `AppDatabase` in `setUp` (real zone), never inside `testWidgets` fakeAsync, or `pumpAndSettle` can hang.
- Pretty error blocks printed by `AppLogger` during negative tests are expected — they mean the guard logged a deliberately induced failure.

---

## Development commands

Windows PowerShell 5.1 does not support `&&`; chain with `;` or separate lines.

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
dart run build_runner build
flutter run -d windows
flutter build windows --debug
flutter build windows --release
flutter build apk --debug
python tools/generate_assets.py
```

Before every commit: `dart format lib test`, `flutter analyze` (must report **No issues found!**), and `flutter test` must all pass.

---

## Adding a title or account

1. Add an entry to `TITLES` (or `SEED_ACCOUNTS`) in `tools/generate_assets.py` with a unique `uid` / `id` and fake email only.
2. Run `python tools/generate_assets.py` to regenerate artwork and `assets/data/dummy_data.json`.
3. Seed the new entry into your mockapi.io `titles` / `accounts` resource — the app reads from mockapi.io, not from the bundled JSON at runtime.
4. If adding a genre chip, add it to `FilterTitles.availableGenres` in `features/discover/domain/usecases/filter_titles.dart`.
5. Run format, analyze, and tests.

---

## Common problems

**`Undefined name _$...` on a model:** run `dart run build_runner build`; if the model moved, remove its stale generated files from the old folder.

**`'Title' is defined in both flutter/material.dart and title.dart`:** use `import 'package:flutter/material.dart' hide Title;`.

**Poster/logo not found in a widget test:** use real bundled paths (`assets/posters/t01.png`, `assets/backdrops/t01.png`) in fake `Title` objects.

**`pumpAndSettle timed out` / hanging widget test:** do not call `SharedPreferences.getInstance()` or real SQLite queries inside `testWidgets` fakeAsync; initialize them in `setUp` or override `collectionRepositoryProvider` / `databaseProvider` with fakes.

**SQLite errors on desktop:** ensure `AppDatabase.initialize()` ran (`sqfliteFfiInit()` + `databaseFactoryFfi`), and always `await database.close()` in tests.

**`NetworkFailure: Mock API base URL is not configured`:** set your `https://<project>.mockapi.io` URL in Settings. Without it, remote datasources deliberately refuse to make invalid requests.

**404 / HTML from mockapi.io:** verify resource names (`titles`, `accounts`, `favorites`, `watchlist`), that the base URL does not already end in `/titles`, and that `/titles` returns a JSON array.

**`ref.read` vs `ref.watch`:** use `ref.watch` in `build` and in provider bodies (to chain upstream providers); use `ref.read` in callbacks to invoke use cases/actions once.

---

## Contributor rules

1. **Dependencies point inward:** Presentation → Use Case → Domain interface ← Data implementation. Never invert that arrow.
2. **`domain/` is pure Dart:** no Flutter widgets, Riverpod, Freezed, `json_serializable`, `sqflite`, or `dio`.
3. **Providers are the only wiring point:** only `presentation/providers/*_providers.dart` may name concrete `data/` implementations; providers expose Domain interfaces.
4. **Use `RepositoryMixin.guard`** in every data repository; pass non-sensitive `context` maps and throw typed `AppFailure`s.
5. **Keep data ownership strict:** no `titles` or `accounts` SQLite tables, no local catalog datasource, no local credentials, no passwords in logs or UI after sign-in.
6. **Feature isolation:** pages/widgets never import another feature's pages/widgets. Approved sharing: `title` domain entity + `shared/widgets/TitleCard`, `catalog` providers, `collections` domain kinds/providers. Put widgets used by 3+ unrelated areas in `lib/shared/widgets/`.
7. **Every repository method sits behind a use case** that providers call. Keep use cases pure Dart.
8. **Package imports over deep relative chains** inside `lib/` and `test/` (only `part` directives are relative).
9. **Small `StatelessWidget` classes** over `_buildX()` methods; `const` constructors where possible.
10. **Riverpod 3 style:** `NotifierProvider` for mutable UI state, `FutureProvider` + `.when(...)` for async loads, `FutureProvider.family` for parameterized reads, `.value` instead of `valueOrNull`.
11. **Error handling & safety:** check `if (!context.mounted) return;` after any `await` before using `context`; preserve stack traces with `Error.throwWithStackTrace`; prefer `context.canPop() ? context.pop() : context.go(RoutePaths.home)`.
12. **No magic strings or raw hex colors:** use `RoutePaths`, `AssetPaths`, and `AppColors` (plus alpha variants).
13. **File header doc comment on every hand-written Dart file** (`/// Layer: ...` / `/// Purpose: ...` / `library;`), `///` doc comments on public APIs/providers, and `//` inline comments only for non-obvious **why** (e.g. transaction outbox, `ConflictAlgorithm.ignore`, `Offstage` + `TickerMode`).
14. **Never edit `*.freezed.dart` / `*.g.dart`**; regenerate with `dart run build_runner build`.
15. **Accessibility & scope:** 44 × 44 px minimum tap targets, tooltips on icon-only buttons, `loading`/`error`/`empty`/populated states for async screens, no web dependencies or platform-specific web code.
16. **Naming:** `snake_case` files/folders; `PascalCase` types; `*Repository` interface in `domain/` and `*RepositoryImpl` / `Remote*Repository` in `data/`; datasource names say **where** data comes from (`RemoteApiTitleDataSource`, `CollectionLocalDataSource`); `camelCaseProvider` for providers.
17. **Git workflow:** backup/WIP branch is **`DEV`** (`https://github.com/iliya-yekta/movie-showcase.git`); do not commit WIP directly to `main` — `main` is updated by merging `DEV` at stable milestones. Use clear commit messages and never commit real credentials.

---

## Roadmap

- [x] Feature-first + Clean Architecture with pure use-case bridge and `RepositoryMixin`.
- [x] Split `title`, `catalog`, and `collections` into separate feature folders.
- [x] Remote-only mockapi.io catalog and accounts; no local `titles` or `accounts` tables.
- [x] Local-first Favorites/Watchlist with SQLite snapshots, `pending_sync` outbox, idempotent remote mirror, reconnect auto-flush, and manual sync in Settings.
- [x] Live connectivity badge and friendly offline views that hide account details.
- [x] Remote sign-in / registration UI, theme switching, responsive shell, and 66 passing tests.
- [ ] Desktop screenshots and platform-specific packaging guides.
- [ ] Revisit web support once mobile/desktop features are stable.

## License

This project is licensed under the MIT License — see the `LICENSE` file in the repository root.
