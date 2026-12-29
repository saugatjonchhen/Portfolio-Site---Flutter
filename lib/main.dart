import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/theme/app_theme.dart';
import 'providers/portfolio_provider.dart';
import 'router/app_router.dart';

// Riverpod provider for theme state
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // Building the theme starts the font downloads.
  AppTheme.darkTheme;

  // web/index.html shows the name until the first frame, so have the content
  // ready for that frame.
  final container = ProviderContainer();
  try {
    await container.read(portfolioProvider.future);
  } catch (_) {
    // The pages show the error.
  }
  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Saugat Jonchhen | Senior Mobile Developer',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
