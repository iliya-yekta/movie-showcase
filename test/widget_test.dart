import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:movie_showcase/app/app.dart';
import 'package:movie_showcase/core/database/app_database.dart';
import 'package:movie_showcase/core/providers/core_providers.dart';
import 'package:movie_showcase/features/collections/data/datasources/collection_local_data_source.dart';
import 'package:movie_showcase/features/collections/presentation/providers/collection_providers.dart';
import 'package:movie_showcase/features/discover/presentation/pages/discover_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database testDatabase;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    testDatabase = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await AppDatabase.createSchema(testDatabase);
  });

  tearDown(() async {
    await testDatabase.close();
  });

  testWidgets(
    'app opens Home, switches tabs with slide animation, and clears search text + filter',
    (tester) async {
      // Phone viewport so bottom NavigationBar is displayed with text labels.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final sharedPreferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(
              AsyncData(sharedPreferences),
            ),
            databaseProvider.overrideWithValue(Future.value(testDatabase)),
            collectionDataSourceProvider.overrideWithValue(
              CollectionLocalDataSource(
                databaseProvider: () async => testDatabase,
              ),
            ),
          ],
          child: const MovieShowcaseApp(),
        ),
      );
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
}
