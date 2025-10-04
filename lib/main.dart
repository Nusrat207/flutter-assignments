import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_router.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Note Taking App',
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF8F8F8),
        textTheme: Theme.of(context)
            .textTheme
            .apply(fontSizeFactor: settings.fontSize / 16.0),
      ),
      darkTheme: ThemeData.dark().copyWith(
        textTheme: Theme.of(context)
            .textTheme
            .apply(fontSizeFactor: settings.fontSize / 16.0),
      ),
      routerConfig: router,
    );
  }
}