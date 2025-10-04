import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: isDark ? theme.appBarTheme.backgroundColor : Colors.white,
        foregroundColor: isDark ? theme.colorScheme.onSurface : Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Font Size",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Slider(
              value: settings.fontSize,
              min: 12.0,
              max: 24.0,
              divisions: 6,
              label: settings.fontSize.toStringAsFixed(0),
              onChanged: (value) => notifier.updateFontSize(value),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.teal.shade900.withOpacity(0.3) : Colors.teal.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "This is how your notes will look",
                style: TextStyle(fontSize: settings.fontSize,color: theme.colorScheme.onSurface,),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              "Theme",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            SwitchListTile(
              title: const Text("Dark Mode"),
              value: settings.isDarkMode,
              onChanged: (value) => notifier.toggleTheme(value),
            ),
          ],
        ),
      ),
    );
  }
}