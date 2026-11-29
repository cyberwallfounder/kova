import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KovaTheme {
  // Light Palette
  static const Color lightBg = Color(0xFFF7F8FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBubbleReceived = Color(0xFFEBEDF2);
  static const Color lightText = Color(0xFF14171F);
  static const Color lightSubtext = Color(0xFF6B7280);

  // Midnight Slate Dark Palette (No harsh pure black)
  static const Color darkBg = Color(0xFF131722);
  static const Color darkCard = Color(0xFF1E2433);
  static const Color darkBubbleReceived = Color(0xFF262E40);
  static const Color darkText = Color(0xFFF3F4F6);
  static const Color darkSubtext = Color(0xFF9CA3AF);

  // Shared Kova Brand Accent
  static const Color accent = Color(0xFF5865F2);

  static ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        primaryColor: accent,
        cardColor: lightCard,
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBg,
          foregroundColor: lightText,
          elevation: 0,
        ),
        colorScheme: const ColorScheme.light(
          primary: accent,
          surface: lightCard,
          onSurface: lightText,
        ),
      );

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        primaryColor: accent,
        cardColor: darkCard,
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBg,
          foregroundColor: darkText,
          elevation: 0,
        ),
        colorScheme: const ColorScheme.dark(
          primary: accent,
          surface: darkCard,
          onSurface: darkText,
        ),
      );
}

// State controller for instant Light <-> Dark switching
class ThemeController extends ChangeNotifier {
  bool _isDark = false;
  bool get isDark => _isDark;

  ThemeController() {
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool('kova_dark_mode') ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kova_dark_mode', _isDark);
  }
}

// Custom Animated Pill Mode Slider Widget
class KovaModeSlider extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const KovaModeSlider({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeInOut,
        width: 64,
        height: 34,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark ? const Color(0xFF262E40) : const Color(0xFFE2E6F0),
          border: Border.all(
            color: isDark ? const Color(0xFF38435C) : const Color(0xFFCBD2E1),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeInOut,
              alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? KovaTheme.accent : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
                  size: 14,
                  color: isDark ? Colors.white : const Color(0xFFF59E0B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
