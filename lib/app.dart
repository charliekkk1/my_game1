import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'state/app_state.dart';

class MyGameApp extends StatelessWidget {
  const MyGameApp({super.key});

  static const double _fontScale = 1.25; // <-- global knob

  TextStyle? _scaleStyle(TextStyle? s) {
    if (s == null) return null;
    final fs = s.fontSize;
    // Only scale styles that already define a font size
    if (fs == null) return s;
    return s.copyWith(fontSize: fs * _fontScale);
  }

  TextTheme _scaledTextTheme(TextTheme base) {
    return TextTheme(
      displayLarge: _scaleStyle(base.displayLarge),
      displayMedium: _scaleStyle(base.displayMedium),
      displaySmall: _scaleStyle(base.displaySmall),
      headlineLarge: _scaleStyle(base.headlineLarge),
      headlineMedium: _scaleStyle(base.headlineMedium),
      headlineSmall: _scaleStyle(base.headlineSmall),
      titleLarge: _scaleStyle(base.titleLarge),
      titleMedium: _scaleStyle(base.titleMedium),
      titleSmall: _scaleStyle(base.titleSmall),
      bodyLarge: _scaleStyle(base.bodyLarge),
      bodyMedium: _scaleStyle(base.bodyMedium),
      bodySmall: _scaleStyle(base.bodySmall),
      labelLarge: _scaleStyle(base.labelLarge),
      labelMedium: _scaleStyle(base.labelMedium),
      labelSmall: _scaleStyle(base.labelSmall),
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = ThemeData.light().textTheme;
    final scaled = _scaledTextTheme(base);

    return ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: MaterialApp(
        title: 'Reversed Finder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'BebasNeue',
          textTheme: scaled,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
