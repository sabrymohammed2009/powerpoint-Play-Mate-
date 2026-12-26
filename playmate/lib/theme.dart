import 'dart:ui' show FontFeature, PathMetric;
import 'package:flutter/material.dart';

/// "Court lines": flat court-surface colours divided by thin white painted lines.
class AppTheme {
  static const seed = Color(0xFF13919F); // brand teal
  static const court = Color(0xFF0F7A84); // brand teal deep enough for white text

  /// Black or white, whichever is opposite to [background].
  static Color onColor(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark ? Colors.white : Colors.black;

  /// Tabular figures so times, prices and points line up.
  static const tabular = [FontFeature.tabularFigures()];

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final ground = dark ? const Color(0xFF0B1315) : const Color(0xFFF2F5F5);
    final card = dark ? const Color(0xFF142023) : Colors.white;
    final base0 = ColorScheme.fromSeed(seedColor: seed, brightness: b, surface: ground);
    // Text is always the opposite of its background: black on light, white on dark.
    final cs = base0.copyWith(
      primary: dark ? const Color(0xFF4FC3CC) : court,
      surfaceContainerLowest: card,
      surfaceContainerLow: card,
      surfaceContainer: dark ? const Color(0xFF182629) : const Color(0xFFE9EEEF),
      surfaceContainerHigh: dark ? const Color(0xFF1D2D31) : const Color(0xFFE3E9EA),
      surfaceContainerHighest: dark ? const Color(0xFF243639) : const Color(0xFFDCE4E5),
      outlineVariant: dark ? const Color(0xFF2A3C40) : const Color(0xFFD5DEDF),
    );
    final on = cs.copyWith(
      onSurface: onColor(cs.surface),
      onSurfaceVariant: onColor(cs.surface).withValues(alpha: 0.72),
      onPrimary: onColor(cs.primary),
      onPrimaryContainer: onColor(cs.primaryContainer),
      onSecondary: onColor(cs.secondary),
      onSecondaryContainer: onColor(cs.secondaryContainer),
      onTertiary: onColor(cs.tertiary),
      onTertiaryContainer: onColor(cs.tertiaryContainer),
      onError: onColor(cs.error),
      onErrorContainer: onColor(cs.errorContainer),
      onInverseSurface: onColor(cs.inverseSurface),
    );

    final base = ThemeData(colorScheme: on, useMaterial3: true, brightness: b);
    final r12 = BorderRadius.circular(12);
    final r10 = BorderRadius.circular(10);
    final t = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: ground,
      textTheme: t.copyWith(
        headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.6),
        titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
        titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: ground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: on.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: card,
        shape: RoundedRectangleBorder(borderRadius: r12, side: BorderSide(color: on.outlineVariant)),
        clipBehavior: Clip.antiAlias,
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 12, contentPadding: EdgeInsets.symmetric(horizontal: 16)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: r10, borderSide: BorderSide(color: on.outlineVariant)),
        enabledBorder: OutlineInputBorder(borderRadius: r10, borderSide: BorderSide(color: on.outlineVariant)),
        focusedBorder: OutlineInputBorder(borderRadius: r10, borderSide: BorderSide(color: on.primary, width: 2)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: r10),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: on.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: r10),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: r10),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: on.outlineVariant),
        backgroundColor: card,
        selectedColor: on.primary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, color: on.onSurface),
        secondaryLabelStyle: TextStyle(fontWeight: FontWeight.w600, color: on.onPrimary),
        checkmarkColor: on.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 68,
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: on.primary.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(borderRadius: r10),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? on.primary : on.onSurfaceVariant)),
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? on.onSurface : on.onSurfaceVariant)),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: card,
        indicatorColor: on.primary.withValues(alpha: 0.14),
        indicatorShape: RoundedRectangleBorder(borderRadius: r10),
        selectedIconTheme: IconThemeData(color: on.primary),
        unselectedIconTheme: IconThemeData(color: on.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(fontWeight: FontWeight.w700, color: on.onSurface, fontSize: 12),
        unselectedLabelTextStyle: TextStyle(color: on.onSurfaceVariant, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: r10),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: r10),
          side: BorderSide(color: on.outlineVariant),
          selectedBackgroundColor: on.primary,
          selectedForegroundColor: on.onPrimary,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearMinHeight: 6,
        borderRadius: BorderRadius.circular(3),
        linearTrackColor: on.surfaceContainerHighest,
      ),
      dividerTheme: DividerThemeData(color: on.outlineVariant, space: 1, thickness: 1),
    );
  }
}

/// Court-surface colour per sport.
Color sportColor(String sport) => switch (sport) {
      'Football' => const Color(0xFF2E7A4E),
      'Basketball' => const Color(0xFFB9622A),
      'Tennis' => const Color(0xFFAE4F38),
      'Volleyball' => const Color(0xFFC99A3F),
      'Padel' => const Color(0xFF2B5FAF),
      'Badminton' => const Color(0xFF684DAB),
      _ => AppTheme.court,
    };

/// Icon for each sport.
IconData sportIcon(String sport) => switch (sport) {
      'Football' => Icons.sports_soccer,
      'Basketball' => Icons.sports_basketball,
      'Tennis' => Icons.sports_tennis,
      'Volleyball' => Icons.sports_volleyball,
      'Padel' => Icons.sports_tennis,
      'Badminton' => Icons.sports,
      _ => Icons.sports,
    };

/// White court markings for a sport, drawn as a top-down court that fills the box.
/// [progress] 0..1 draws the lines in, for the one entrance moment.
class CourtLinesPainter extends CustomPainter {
  final String sport;
  final double progress;
  final double opacity;
  CourtLinesPainter(this.sport, {this.progress = 1, this.opacity = 0.32});

  @override
  void paint(Canvas canvas, Size size) {
    // Lines fade toward the left, where text sits, so markings never fight the words.
    final p = Paint()
      ..shader = LinearGradient(colors: [
        Colors.white.withValues(alpha: opacity * 0.22),
        Colors.white.withValues(alpha: opacity),
      ], stops: const [0.55, 0.95])
          .createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    const inset = 14.0;
    final r = Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2);
    final w = r.width, h = r.height, cx = r.center.dx, cy = r.center.dy;
    final path = Path()..addRect(r);

    void line(double x1, double y1, double x2, double y2) => path
      ..moveTo(x1, y1)
      ..lineTo(x2, y2);

    switch (sport) {
      case 'Basketball':
        line(cx, r.top, cx, r.bottom);
        path.addOval(Rect.fromCircle(center: r.center, radius: h * 0.16));
        final kw = w * 0.17, kh = h * 0.34;
        path.addRect(Rect.fromLTWH(r.left, cy - kh / 2, kw, kh));
        path.addRect(Rect.fromLTWH(r.right - kw, cy - kh / 2, kw, kh));
        path.addArc(Rect.fromCircle(center: Offset(r.left, cy), radius: h * 0.42), -1.2, 2.4);
        path.addArc(Rect.fromCircle(center: Offset(r.right, cy), radius: h * 0.42), 3.14159 - 1.2, 2.4);
      case 'Tennis' || 'Badminton':
        final alley = h * (sport == 'Tennis' ? 0.12 : 0.08);
        line(r.left, r.top + alley, r.right, r.top + alley);
        line(r.left, r.bottom - alley, r.right, r.bottom - alley);
        line(cx, r.top, cx, r.bottom); // net
        final sv = w * (sport == 'Tennis' ? 0.27 : 0.12);
        line(cx - sv, r.top + alley, cx - sv, r.bottom - alley);
        line(cx + sv, r.top + alley, cx + sv, r.bottom - alley);
        line(cx - sv, cy, cx + sv, cy);
      case 'Padel':
        line(cx, r.top, cx, r.bottom); // net
        final sv = w * 0.30;
        line(cx - sv, r.top, cx - sv, r.bottom);
        line(cx + sv, r.top, cx + sv, r.bottom);
        line(cx - sv, cy, cx + sv, cy);
      case 'Volleyball':
        line(cx, r.top, cx, r.bottom);
        line(cx - w / 6, r.top, cx - w / 6, r.bottom);
        line(cx + w / 6, r.top, cx + w / 6, r.bottom);
      default: // Football and the home court
        line(cx, r.top, cx, r.bottom);
        path.addOval(Rect.fromCircle(center: r.center, radius: h * 0.2));
        final bw = w * 0.13, bh = h * 0.5;
        path.addRect(Rect.fromLTWH(r.left, cy - bh / 2, bw, bh));
        path.addRect(Rect.fromLTWH(r.right - bw, cy - bh / 2, bw, bh));
    }

    if (progress >= 1) {
      canvas.drawPath(path, p);
      return;
    }
    for (final PathMetric m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), p);
    }
  }

  @override
  bool shouldRepaint(CourtLinesPainter old) =>
      old.sport != sport || old.progress != progress || old.opacity != opacity;
}
