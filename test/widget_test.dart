import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/app/app.dart';
import 'package:movie_showcase/core/constants/asset_paths.dart';
import 'package:movie_showcase/core/connectivity/connectivity_service.dart';
import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_item.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/discover/presentation/pages/discover_page.dart';
import 'package:movie_showcase/features/title/data/datasources/title_data_source.dart';
import 'package:movie_showcase/features/title/data/models/title_model.dart';
import 'package:movie_showcase/features/title/presentation/providers/title_providers.dart';

import 'helpers/in_memory_collection_repository.dart';
import 'helpers/test_data.dart';

/// Feeds the bundled seed titles into the remote data source boundary so widget
/// tests exercise real use cases/repositories without an internet connection.
class _BundledTitleDataSource implements TitleDataSource {
  @override
  Future<List<TitleModel>> loadTitles() async {
    final json = await rootBundle.loadString(AssetPaths.dummyCatalogJson);
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final item in decoded['titles'] as List<dynamic>)
        TitleModel.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database testDatabase;
  late SharedPreferences testPreferences;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Platform/SQLite initialization runs in the real zone (never fakeAsync).
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testPreferences = await SharedPreferences.getInstance();
    testDatabase = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await AppDatabase.createSchema(testDatabase);
  });

  tearDown(() async {
    await testDatabase.close();
  });

  /// Builds the real app with every remote boundary overridden by fakes.
  Widget testApp({required bool online}) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(AsyncData(testPreferences)),
        databaseProvider.overrideWithValue(Future.value(testDatabase)),
        collectionRepositoryProvider.overrideWithValue(
          InMemoryCollectionRepository(
            initial: {
              CollectionKind.favorite: {
                't01': CollectionItem(uid: 't01', title: testTitleModel()),
              },
            },
          ),
        ),
        titleDataSourceProvider.overrideWithValue(_BundledTitleDataSource()),
        connectivityServiceProvider.overrideWithValue(
          ConnectivityService(probe: () async => online),
        ),
        isOnlineProvider.overrideWith((ref) => Stream.value(online)),
      ],
      child: const MovieShowcaseApp(),
    );
  }

  testWidgets(
    'app opens Home, switches tabs with slide animation, and clears search text + filter',
    (tester) async {
      // Phone viewport so bottom NavigationBar is displayed with text labels.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(testApp(online: true));
      await tester.pumpAndSettle();

      // Home shell renders with logo title, hero CTA, and 5 bottom destinations.
      expect(find.text('Movie Showcase'), findsOneWidget);
      expect(find.text('View details'), findsOneWidget);
      expect(
        find.widgetWithText(NavigationDestination, 'Discover'),
        findsOneWidget,
      );

      // Switch to Discover tab.
      await tester.tap(find.widgetWithText(NavigationDestination, 'Discover'));
      await tester.pumpAndSettle();

      expect(find.byType(DiscoverPage), findsOneWidget);
      expect(find.text('20 results'), findsOneWidget);

      // Type a search query that narrows results to a single title.
      await tester.enterText(find.byType(TextField), 'Neon Harbor');
      await tester.pumpAndSettle();
      expect(find.text('1 result'), findsOneWidget);

      // Tap the Clear (✕) button: BOTH provider and TextField text must clear.
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.controller!.text, isEmpty);
      expect(find.text('20 results'), findsOneWidget);
    },
  );

  testWidgets(
    'offline shows friendly state, hides account details, and keeps saved lists',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(testApp(online: false));
      await tester.pumpAndSettle();

      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('View details'), findsNothing);

      // Saved Favorites remain fully readable offline from the local snapshot.
      await tester.tap(find.widgetWithText(NavigationDestination, 'Favorites'));
      await tester.pumpAndSettle();
      expect(find.text('The Last Horizon'), findsOneWidget);
      expect(find.text('1 title saved'), findsOneWidget);

      // Account screen hides sign-in form and any account data when offline.
      await tester.tap(find.widgetWithText(NavigationDestination, 'Account'));
      await tester.pumpAndSettle();
      expect(find.text("You're offline"), findsOneWidget);
      expect(find.text('Password'), findsNothing);
      expect(find.text('Sign in'), findsNothing);
    },
  );
}
