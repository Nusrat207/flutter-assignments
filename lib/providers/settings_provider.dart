import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_provider.g.dart';

class SettingsState {
  final bool isDarkMode;
  final double fontSize;

  const SettingsState({
    required this.isDarkMode,
    required this.fontSize,
  });

  SettingsState copyWith({bool? isDarkMode, double? fontSize}) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      fontSize: fontSize ?? this.fontSize,
    );
  }

  static const initial = SettingsState(isDarkMode: false, fontSize: 16.0);
}

@riverpod
class Settings extends _$Settings {
  @override
  SettingsState build() {
    _loadSettings();
    return SettingsState.initial;
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDarkMode') ?? false;
    final fontSize = prefs.getDouble('fontSize') ?? 16.0;
    state = state.copyWith(isDarkMode: isDark, fontSize: fontSize);
  }

  Future<void> toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    state = state.copyWith(isDarkMode: value);
  }

  Future<void> updateFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', size);
    state = state.copyWith(fontSize: size);
  }
}