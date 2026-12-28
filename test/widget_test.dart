import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/core/theme/app_theme.dart';
import 'package:my_portfolio/data/services/portfolio_data_service.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/router/app_router.dart';

/// Google Fonts can't be downloaded in tests, and the default test font is far
/// wider than a real one. Register Roboto under each family the themes use so
/// overflow errors reflect realistic text widths.
Future<void> _loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final families = <String>{};
  // Building the themes starts the downloads; ignore their failures here.
  runZonedGuarded(() {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      final t = theme.textTheme;
      for (final style in [
        t.displayLarge, t.displayMedium, t.displaySmall, //
        t.headlineLarge, t.headlineMedium, t.headlineSmall,
        t.titleLarge, t.titleMedium, t.titleSmall,
        t.bodyLarge, t.bodyMedium, t.bodySmall,
        t.labelLarge, t.labelMedium, t.labelSmall,
      ]) {
        families.add(style!.fontFamily!);
      }
    }
  }, (_, __) {});

  final roboto = File('${Platform.environment['FLUTTER_ROOT']}'
          '/bin/cache/artifacts/material_fonts/Roboto-Bold.ttf')
      .readAsBytesSync();
  for (final family in families) {
    await (FontLoader(family)
          ..addFont(Future.value(ByteData.sublistView(roboto))))
        .load();
  }
}

void main() {
  setUpAll(_loadFonts);
  // Cached asset futures belong to the previous test's zone and never complete.
  setUp(rootBundle.clear);

  const pages = {
    '/': 'SENIOR',
    '/resume': 'My Professional Resume',
    '/portfolio': 'Featured Projects',
    '/blogs': 'Latest Articles',
    '/blogs/interactive-pie-chart-flutter': 'Back to Articles',
    '/blogs/does-not-exist': 'Blog post not found',
  };

  for (final MapEntry(key: path, value: text) in pages.entries) {
    for (final size in const [Size(375, 812), Size(1440, 900)]) {
      testWidgets('$path renders at ${size.width.toInt()}px', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        AppRouter.router.go(path);
        await tester.pumpWidget(const ProviderScope(child: MyApp()));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }

        expect(find.text(text), findsOneWidget);
      });
    }
  }

  test('project links are absolute https URLs', () async {
    for (final project in await PortfolioDataService.loadProjects()) {
      for (final url in [
        project.demoUrl,
        project.sourceUrl,
        project.imageUrl
      ]) {
        if (url == null) continue;
        expect(Uri.parse(url).isScheme('https'), isTrue,
            reason: '${project.id}: $url');
      }
    }
  });
}
