import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/core/constants/app_constants.dart';
import 'package:my_portfolio/core/theme/app_theme.dart';
import 'package:my_portfolio/core/utils/article_sections.dart';
import 'package:my_portfolio/core/utils/month_range.dart';
import 'package:my_portfolio/data/content/blog_content.dart';
import 'package:my_portfolio/data/models/experience.dart';
import 'package:my_portfolio/data/services/portfolio_data_service.dart';
import 'package:my_portfolio/main.dart';
import 'package:my_portfolio/presentation/components/career_chart.dart';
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

Future<void> _open(WidgetTester tester, String path, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  AppRouter.router.go(path);
  await tester.pumpWidget(const ProviderScope(child: MyApp()));
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Experience _job(String name, String duration) => Experience(
    title: 'Developer',
    company: name,
    shortName: name,
    duration: duration,
    description: '',
    achievements: const []);

void main() {
  setUpAll(_loadFonts);
  // Cached asset futures belong to the previous test's zone and never complete.
  setUp(rootBundle.clear);

  const desktop = Size(1440, 900);
  const pages = {
    '/': 'Download resume',
    '/resume': 'Experience',
    '/portfolio': 'Projects',
    '/blogs': 'Blogs',
    '/projects/dumci': 'View on Google Play',
    '/projects/aiden-sap': 'Aiden (SAP)',
    '/projects/does-not-exist': 'Project not found',
    '/blogs/interactive-pie-chart-flutter': 'Next post',
    '/blogs/flutter-seo-canvaskit-netlify': 'Next post',
    '/blogs/does-not-exist': 'Blog post not found',
    '/does-not-exist': 'Page not found',
  };

  for (final MapEntry(key: path, value: text) in pages.entries) {
    for (final size in const [Size(360, 740), Size(768, 1024), desktop]) {
      testWidgets('$path renders at ${size.width.toInt()}px', (tester) async {
        await _open(tester, path, size);
        expect(find.text(text), findsAtLeastNWidgets(1));
      });
    }
  }

  testWidgets('old addresses open at their section and hold it until scrolled',
      (tester) async {
    await _open(tester, '/resume', desktop);
    final job = find.text('Bits Kraft');
    double top() => tester.getTopLeft(job).dy;
    expect(top(), inInclusiveRange(48, 200));

    // The page changes height, as it does when the fonts arrive.
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(top(), inInclusiveRange(48, 200));

    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .moveTo(0);
    await _settle(tester);
    tester.view.physicalSize = desktop;
    await _settle(tester);
    expect(top(), greaterThan(desktop.height));
  });

  testWidgets('the panel stays put and the chart follows the scroll',
      (tester) async {
    await _open(tester, '/', desktop);
    final name = find.text('Saugat Jonchhen');
    final before = tester.getTopLeft(name);
    expect(find.text('Bits Kraft, Nov 2024 – Present'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bar-6')));
    await _settle(tester);
    expect(tester.getTopLeft(name), before);
    expect(find.text('Omlot Express, May 2019 – Sep 2019'), findsOneWidget);

    // Still clickable after it has moved with the page.
    await tester.tap(find.byKey(const ValueKey('bar-3')));
    await _settle(tester);
    expect(find.text('Nectar Digit, Jun 2021 – Dec 2021'), findsOneWidget);
  });

  testWidgets('a taller panel can be read to its end on a short window',
      (tester) async {
    const short = Size(1280, 500);
    await _open(tester, '/', short);
    // The home page remembers where the previous test left it.
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await _settle(tester);
    expect(tester.getBottomLeft(find.text('Facebook')).dy,
        greaterThan(short.height));
    await tester.ensureVisible(find.text('Skills').last);
    await _settle(tester);
    expect(
        tester.getBottomLeft(find.text('Facebook')).dy, lessThan(short.height));
  });

  testWidgets('the home page keeps its place behind a project', (tester) async {
    await _open(tester, '/', desktop);
    await tester.ensureVisible(find.text('Jageer'));
    await _settle(tester);
    final before = tester.getTopLeft(find.text('Jageer'));
    await tester.tap(find.text('Jageer'));
    await _settle(tester);
    expect(find.text('Next project'), findsOneWidget);
    await tester.tap(find.text('Back to Saugat Jonchhen'));
    await _settle(tester);
    expect(tester.getTopLeft(find.text('Jageer')), before);
  });

  testWidgets('rotating a phone on a project page works', (tester) async {
    await _open(tester, '/', const Size(390, 844));
    AppRouter.router.go('/projects/dumci');
    await _settle(tester);
    tester.view.physicalSize = const Size(844, 390);
    await _settle(tester);
    AppRouter.router.go('/');
    await _settle(tester);
    expect(find.text('Download resume'), findsOneWidget);
  });

  for (final size in [desktop, const Size(390, 844)]) {
    testWidgets('both resumes can be chosen at ${size.width.toInt()} px',
        (tester) async {
      await _open(tester, '/', size);
      final button = find.text('Download resume');
      await tester.ensureVisible(button);
      await _settle(tester);
      for (final MapEntry(key: name, value: url)
          in AppConstants.resumes.entries) {
        expect(File('web$url').existsSync(), isTrue);
        expect(find.text(name), findsNothing);
        await tester.tap(button);
        await _settle(tester);
        expect(find.text(name).hitTestable(), findsOneWidget);
        await tester.tap(button);
        await _settle(tester);
      }
    });
  }

  testWidgets('hidden projects stay off the site', (tester) async {
    final all =
        json.decode(File('assets/data/projects.json').readAsStringSync())
            as List<dynamic>;
    await _open(tester, '/', desktop);
    for (final project in all) {
      expect(find.text(project['title']),
          project['hidden'] == true ? findsNothing : findsOneWidget);
    }
    for (final project in all.where((p) => p['hidden'] == true)) {
      AppRouter.router.go('/projects/${project['id']}');
      await _settle(tester);
      expect(find.text('Project not found'), findsOneWidget);
    }
  });

  testWidgets('certifications link to their credential', (tester) async {
    await _open(tester, '/', desktop);
    final certifications =
        await tester.runAsync(PortfolioDataService.loadCertifications);
    for (final item in certifications!) {
      expect(find.text(item.title), findsOneWidget);
      if (item.url != null) {
        expect(Uri.parse(item.url!).isScheme('https'), isTrue);
      }
    }
    expect(find.text('Show credential'),
        findsNWidgets(certifications.where((c) => c.url != null).length));
  });

  testWidgets('light mode can be switched on', (tester) async {
    await _open(tester, '/', desktop);
    await tester.tap(find.text('Light mode'));
    await _settle(tester);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(Theme.of(tester.element(find.text('Dark mode'))).brightness,
        Brightness.light);
  });

  testWidgets('the career chart is drawn from the job dates', (tester) async {
    Future<double> widthOf(int bar, List<Experience> jobs) async {
      await tester.pumpWidget(MaterialApp(
          home: Center(
              child: SizedBox(
                  width: 240,
                  child: CareerChart(
                      jobs: jobs,
                      current: 0,
                      now: DateTime(2024, 12),
                      onSelect: (_) {})))));
      return tester.getSize(find.byKey(ValueKey('bar-$bar'))).width;
    }

    final first = _job('First', 'January 2023 – December 2023');
    expect(await widthOf(0, [first]), 240);
    final both = [_job('Second', 'January 2024 – Present'), first];
    expect(await widthOf(0, both), 120);
    expect(await widthOf(1, both), 120);
    expect(
        tester.getTopRight(find.text('Now')).dx -
            tester.getTopLeft(find.text('2023')).dx,
        240);
    // A typo hides one bar and nothing else.
    expect(
        await widthOf(0, [first, _job('Typo', 'Janury 2024 – Present')]), 240);
    expect(find.byKey(const ValueKey('bar-1')), findsNothing);
  });

  test('every job in experience.json has readable dates', () async {
    for (final job in await PortfolioDataService.loadExperience()) {
      expect(parseMonthRange(job.duration, DateTime(2026, 12)), isNotNull,
          reason: '${job.company}: "${job.duration}"');
    }
  });

  test('project links are https and screenshots exist', () async {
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
      for (final path in project.screenshots) {
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });

  test('articles split at headings, ignoring spacing and code', () {
    expect(
        splitArticle('# Title\n\n## One\ntext\n##\n---\n##\n'
            '## Two\n```\n## not a heading\n```'),
        [
          (title: 'One', body: 'text'),
          (title: 'Two', body: '```\n## not a heading\n```'),
        ]);
    for (final blog in BlogsContent.blogs) {
      expect(splitArticle(blog.content).first.title, isNotEmpty);
    }
  });
}
