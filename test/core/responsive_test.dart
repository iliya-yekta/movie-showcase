import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';

void main() {
  test('responsive breakpoints cover phone, tablet, laptop and desktop', () {
    expect(Breakpoints.tablet, 600);
    expect(Breakpoints.laptop, 1024);
    expect(Breakpoints.desktop, 1440);
  });

  testWidgets('phone uses bottom navigation and two grid columns', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(Builder(builder: (context) {
      expect(context.isMobile, isTrue);
      expect(context.usesBottomNavigation, isTrue);
      expect(context.titleGridColumns, 2);
      return const SizedBox();
    }));
  });

  testWidgets('laptop uses more columns', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(Builder(builder: (context) {
      expect(context.isLaptop, isTrue);
      expect(context.titleGridColumns, 4);
      return const SizedBox();
    }));
  });
}
