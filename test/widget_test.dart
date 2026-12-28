import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:movie_showcase/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  testWidgets('app renders its movie showcase shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MovieShowcaseApp()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Movie Showcase'), findsOneWidget);
  });
}
