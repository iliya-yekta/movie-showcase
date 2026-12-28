import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  static const tablet = 600;
  static const laptop = 1024;
  static const desktop = 1440;
}

enum DeviceType { mobile, tablet, laptop, desktop }

extension ResponsiveContext on BuildContext {
  double get width => MediaQuery.sizeOf(this).width;
  double get height => MediaQuery.sizeOf(this).height;

  DeviceType get deviceType {
    if (width >= Breakpoints.desktop) return DeviceType.desktop;
    if (width >= Breakpoints.laptop) return DeviceType.laptop;
    if (width >= Breakpoints.tablet) return DeviceType.tablet;
    return DeviceType.mobile;
  }

  bool get isMobile => deviceType == DeviceType.mobile;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isLaptop => deviceType == DeviceType.laptop;
  bool get isDesktop => deviceType == DeviceType.desktop;

  double get horizontalPadding {
    if (isDesktop) return 48;
    if (isLaptop) return 32;
    if (isTablet) return 24;
    return 16;
  }

  double get spacing {
    if (isDesktop) return 24;
    if (isLaptop) return 20;
    if (isTablet) return 16;
    return 12;
  }

  double get contentMaxWidth {
    if (isDesktop) return 1680;
    if (isLaptop) return 1280;
    if (isTablet) return 980;
    return double.infinity;
  }

  int get titleGridColumns {
    if (width >= 1480) return 5;
    if (width >= 1120) return 4;
    if (width >= 760) return 3;
    if (width >= 460) return 2;
    return 2;
  }

  bool get usesBottomNavigation => isMobile;
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({super.key, required this.mobile, this.tablet, this.laptop, this.desktop});

  final Widget mobile;
  final Widget? tablet;
  final Widget? laptop;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    return switch (context.deviceType) {
      DeviceType.desktop => desktop ?? laptop ?? tablet ?? mobile,
      DeviceType.laptop => laptop ?? tablet ?? mobile,
      DeviceType.tablet => tablet ?? mobile,
      DeviceType.mobile => mobile,
    };
  }
}

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({super.key, required this.child, this.padding = true});

  final Widget child;
  final bool padding;

  @override
  Widget build(BuildContext context) {
    final horizontal = padding ? context.horizontalPadding : 0.0;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
          child: Padding(padding: EdgeInsets.symmetric(horizontal: horizontal), child: child),
        ),
      ),
    );
  }
}
