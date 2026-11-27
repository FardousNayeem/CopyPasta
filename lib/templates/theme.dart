import 'package:flutter/material.dart';

/// Spacing scale. Every gap and inset in the app is one of these, so screens
/// line up with each other without anyone measuring.
class Space {
  Space._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Left and right inset of every screen's content.
  static const double gutter = 20;
}

/// Corner radii. Small for badges and checkboxes, medium for controls, large
/// for the few surfaces that stand on the page (list tiles, dialogs, sheets).
class Radii {
  Radii._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// The colours the app is built from.
///
/// Warm graphite neutrals with one saffron accent. The accent is the app's
/// voice: it marks the main action, links and live state, and nothing else
/// gets a colour of its own.
class _Palette {
  const _Palette({
    required this.brightness,
    required this.bg,
    required this.lowest,
    required this.low,
    required this.mid,
    required this.high,
    required this.highest,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.danger,
    required this.onDanger,
    required this.dangerSoft,
    required this.onDangerSoft,
  });

  final Brightness brightness;
  final Color bg, lowest, low, mid, high, highest;
  final Color ink, inkMuted, line, hairline;
  final Color accent, onAccent, accentSoft, onAccentSoft;
  final Color danger, onDanger, dangerSoft, onDangerSoft;

  static const dark = _Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF131211),
    lowest: Color(0xFF0E0D0C),
    low: Color(0xFF1B1A18),
    mid: Color(0xFF21201D),
    high: Color(0xFF292724),
    highest: Color(0xFF32302C),
    ink: Color(0xFFEDEAE5),
    inkMuted: Color(0xFFA29D95),
    line: Color(0xFF4A4741),
    hairline: Color(0xFF2B2926),
    accent: Color(0xFFF5A04E),
    onAccent: Color(0xFF231203),
    accentSoft: Color(0xFF3A2816),
    onAccentSoft: Color(0xFFFFD6B0),
    danger: Color(0xFFFF8C7A),
    onDanger: Color(0xFF3A0B05),
    dangerSoft: Color(0xFF3B1913),
    onDangerSoft: Color(0xFFFFD6CF),
  );

  static const light = _Palette(
    brightness: Brightness.light,
    bg: Color(0xFFFAF8F5),
    lowest: Color(0xFFFFFFFF),
    low: Color(0xFFF3F0EB),
    mid: Color(0xFFEEEAE4),
    high: Color(0xFFE7E2DB),
    highest: Color(0xFFDFD9D0),
    ink: Color(0xFF1C1A17),
    inkMuted: Color(0xFF6A645C),
    line: Color(0xFFB9B1A6),
    hairline: Color(0xFFE4DED5),
    accent: Color(0xFFB4530F),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFFBE4D0),
    onAccentSoft: Color(0xFF4A2005),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    dangerSoft: Color(0xFFFBE3DF),
    onDangerSoft: Color(0xFF5C0F09),
  );

  ColorScheme toScheme() => ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: onAccent,
    primaryContainer: accentSoft,
    onPrimaryContainer: onAccentSoft,
    secondary: inkMuted,
    onSecondary: bg,
    secondaryContainer: high,
    onSecondaryContainer: ink,
    tertiary: accent,
    onTertiary: onAccent,
    error: danger,
    onError: onDanger,
    errorContainer: dangerSoft,
    onErrorContainer: onDangerSoft,
    surface: bg,
    onSurface: ink,
    onSurfaceVariant: inkMuted,
    surfaceDim: lowest,
    surfaceBright: highest,
    surfaceContainerLowest: lowest,
    surfaceContainerLow: low,
    surfaceContainer: mid,
    surfaceContainerHigh: high,
    surfaceContainerHighest: highest,
    outline: line,
    outlineVariant: hairline,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: ink,
    onInverseSurface: bg,
    inversePrimary: accent,
    // No tint: elevation is shown by the surface steps above, not by
    // washing the accent over everything that floats.
    surfaceTint: Colors.transparent,
  );
}

/// One accent, one type scale, one spacing scale, two modes.
class AppTheme {
  AppTheme._();

  /// Bundled with the app, not fetched at run time. See the fonts block in
  /// `pubspec.yaml` for why.
  static const String sansFamily = 'Mukta';
  static const String monoFamily = 'JetBrainsMono';

  /// Corner radius for controls: fields, buttons, menus, rows.
  static const double radius = Radii.md;
  static final BorderRadius borderRadius = BorderRadius.circular(radius);

  static const Duration quick = Duration(milliseconds: 160);

  static ThemeData light() => _build(_Palette.light);
  static ThemeData dark() => _build(_Palette.dark);

  static TextTheme _textTheme(Color ink, Color muted) {
    TextStyle style(
      double size,
      FontWeight weight,
      double spacing, {
      double height = 1.3,
      Color? color,
    }) => TextStyle(
      fontFamily: sansFamily,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: height,
      color: color ?? ink,
    );

    return TextTheme(
      displaySmall: style(34, FontWeight.w700, -0.8, height: 1.15),
      headlineMedium: style(28, FontWeight.w700, -0.6, height: 1.2),
      headlineSmall: style(24, FontWeight.w700, -0.4, height: 1.2),
      titleLarge: style(21, FontWeight.w600, -0.3, height: 1.25),
      titleMedium: style(16.5, FontWeight.w600, -0.1),
      titleSmall: style(14.5, FontWeight.w600, 0),
      bodyLarge: style(16, FontWeight.w400, 0, height: 1.45),
      bodyMedium: style(14.5, FontWeight.w400, 0, height: 1.45),
      bodySmall: style(13, FontWeight.w400, 0.1, height: 1.4, color: muted),
      labelLarge: style(14, FontWeight.w600, 0.1),
      labelMedium: style(12.5, FontWeight.w600, 0.3, color: muted),
      labelSmall: style(12, FontWeight.w500, 0.2, color: muted),
    );
  }

  static ThemeData _build(_Palette p) {
    final scheme = p.toScheme();
    final text = _textTheme(p.ink, p.inkMuted);
    final control = RoundedRectangleBorder(borderRadius: borderRadius);
    final large = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.lg),
    );
    const controlPadding = EdgeInsets.symmetric(
      horizontal: Space.lg + 2,
      vertical: Space.md,
    );
    const minButton = Size(64, 44);

    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      fontFamily: sansFamily,
      // Mukta is subset to Latin, so anything outside that (a note pasted in
      // Bengali, say) falls through to the platform font rather than to
      // rectangles.
      fontFamilyFallback: const [
        'Roboto',
        'Segoe UI',
        'Noto Sans',
        'sans-serif',
      ],
      textTheme: text,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
      hoverColor: p.ink.withValues(alpha: 0.04),
      highlightColor: p.ink.withValues(alpha: 0.06),
      splashColor: p.ink.withValues(alpha: 0.06),
      focusColor: p.accent.withValues(alpha: 0.12),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: Space.gutter,
        toolbarHeight: 60,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: p.ink, size: 22),
        actionsIconTheme: IconThemeData(color: p.inkMuted, size: 22),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: p.low,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.low,
        surfaceTintColor: Colors.transparent,
        shape: large,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.low,
        hoverColor: p.mid,
        hintStyle: text.bodyLarge?.copyWith(
          color: p.inkMuted.withValues(alpha: 0.8),
        ),
        labelStyle: text.bodyMedium?.copyWith(color: p.inkMuted),
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall?.copyWith(color: p.danger),
        // Label sits above the field and helper text below it, so the border
        // never has to double as a label slot.
        border: field(p.hairline),
        enabledBorder: field(p.hairline),
        disabledBorder: field(Colors.transparent),
        focusedBorder: field(p.accent, 1.5),
        errorBorder: field(p.danger),
        focusedErrorBorder: field(p.danger, 1.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: 14,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.3),
        selectionHandleColor: p.accent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          disabledBackgroundColor: p.high,
          disabledForegroundColor: p.inkMuted,
          shape: control,
          padding: controlPadding,
          minimumSize: minButton,
          textStyle: text.labelLarge,
          elevation: 0,
          animationDuration: quick,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.high,
          foregroundColor: p.ink,
          shape: control,
          padding: controlPadding,
          minimumSize: minButton,
          textStyle: text.labelLarge,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          side: BorderSide(color: p.line.withValues(alpha: 0.6)),
          shape: control,
          padding: controlPadding,
          minimumSize: minButton,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          shape: control,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: p.inkMuted,
          hoverColor: p.ink.withValues(alpha: 0.06),
          highlightColor: p.ink.withValues(alpha: 0.08),
          minimumSize: const Size(44, 44),
          shape: control,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 2,
        highlightElevation: 0,
        extendedTextStyle: text.labelLarge?.copyWith(fontSize: 15),
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: control,
        iconColor: p.inkMuted,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall,
        contentPadding: EdgeInsets.zero,
        minVerticalPadding: Space.md,
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(color: p.line, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.accent
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(p.onAccent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? p.onAccent : p.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : p.high,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : p.line,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.high,
        circularTrackColor: Colors.transparent,
        linearMinHeight: 4,
        borderRadius: BorderRadius.circular(2),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.mid,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.xl),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(color: p.inkMuted),
        actionsPadding: const EdgeInsets.fromLTRB(
          Space.xl,
          0,
          Space.xl,
          Space.xl - 4,
        ),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: Space.xl,
          vertical: Space.xl,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.mid,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: p.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(p.high),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(6),
          shadowColor: WidgetStatePropertyAll(
            Colors.black.withValues(alpha: 0.35),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: Space.sm - 2),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.lg),
            ),
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: MenuItemButton.styleFrom(
          foregroundColor: p.ink,
          iconColor: p.inkMuted,
          textStyle: text.bodyLarge,
          minimumSize: const Size(180, 44),
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: p.bg,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: p.accent,
        elevation: 0,
        shape: control,
        insetPadding: const EdgeInsets.fromLTRB(
          Space.lg,
          0,
          Space.lg,
          Space.lg,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.ink,
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        textStyle: text.labelMedium?.copyWith(color: p.bg),
        waitDuration: const Duration(milliseconds: 400),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.low,
        selectedColor: p.accentSoft,
        labelStyle: text.labelLarge?.copyWith(color: p.ink),
        side: BorderSide(color: p.hairline),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      ),
      dividerTheme: DividerThemeData(color: p.hairline, space: 1, thickness: 1),
    );
  }

  /// Muted small caps-like label used above a group of controls.
  static TextStyle sectionLabel(BuildContext context) => Theme.of(
    context,
  ).textTheme.labelMedium!.copyWith(letterSpacing: 0.9, fontSize: 12);

  /// Monospace, for the things that are literally machine values: addresses,
  /// ports, PINs, timestamps.
  ///
  /// [weight] drives the font's own weight axis. Passing `fontWeight` instead
  /// would make Flutter synthesise a slanted, smeared bold, because only one
  /// face of this family is registered.
  static TextStyle mono(
    BuildContext context, {
    double size = 13,
    Color? color,
    int weight = 400,
  }) {
    return TextStyle(
      fontFamily: monoFamily,
      fontSize: size,
      color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      height: 1.4,
      fontVariations: [FontVariation('wght', weight.toDouble())],
    );
  }
}

/// A screen-level group heading: small muted label, optional action on the
/// right. Used instead of wrapping groups in cards.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppTheme.sectionLabel(context),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Icon, one line of help and the main action. Used wherever a list can be
/// empty so every empty screen reads the same way.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final Widget? secondaryAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.xxl,
        vertical: Space.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: scheme.primary),
          ),
          const SizedBox(height: Space.lg),
          Text(title, textAlign: TextAlign.center, style: text.titleMedium),
          const SizedBox(height: Space.xs + 2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          if (action != null || secondaryAction != null) ...[
            const SizedBox(height: Space.xl - 4),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [?action, ?secondaryAction],
            ),
          ],
        ],
      ),
    );
  }
}
