import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';

void main() {
  test('responsive breakpoints cover phone, tablet, laptop and desktop', () {
    expect(Breakpoints.tablet, 600);
    expect(Breakpoints.laptop, 1024);
    expect(Breakpoints.desktop, 1440);
  });

  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size,
    void Function(BuildContext context) verify,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      Builder(
        builder: (context) {
          verify(context);
          return const SizedBox();
        },
      ),
    );
  }

  testWidgets('phone uses bottom navigation and two grid columns', (tester) {
    return pumpAtSize(tester, const Size(390, 844), (context) {
      expect(context.isMobile, isTrue);
      expect(context.usesBottomNavigation, isTrue);
      expect(context.titleGridColumns, 2);
    });
  });

  testWidgets('tablet uses side rail (not bottom bar) and 3 columns', (tester) {
    return pumpAtSize(tester, const Size(800, 1024), (context) {
      expect(context.isTablet, isTrue);
      expect(context.usesBottomNavigation, isFalse);
      expect(context.titleGridColumns, 3);
    });
  });

  testWidgets('laptop uses extended rail and 4 columns', (tester) {
    return pumpAtSize(tester, const Size(1280, 800), (context) {
      expect(context.isLaptop, isTrue);
      expect(context.usesBottomNavigation, isFalse);
      expect(context.titleGridColumns, 4);
    });
  });

  testWidgets('wide desktop uses 5 grid columns', (tester) {
    return pumpAtSize(tester, const Size(1600, 900), (context) {
      expect(context.isDesktop, isTrue);
      expect(context.titleGridColumns, 5);
    });
  });
}
