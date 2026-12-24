import 'package:material_ui/material_ui.dart';

/// Semantic safety colours. There is deliberately no green token: green is
/// never used as a safe-to-touch or success signal anywhere in SnakeSafe.
class SnakeSemanticColors extends ThemeExtension<SnakeSemanticColors> {
  const SnakeSemanticColors({
    required this.emergency,
    required this.onEmergency,
    required this.emergencyContainer,
    required this.onEmergencyContainer,
    required this.emergencyText,
    required this.caution,
    required this.onCaution,
    required this.cautionText,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color emergency;
  final Color onEmergency;
  final Color emergencyContainer;
  final Color onEmergencyContainer;
  final Color emergencyText;
  final Color caution;
  final Color onCaution;
  final Color cautionText;
  final Color infoContainer;
  final Color onInfoContainer;

  static const SnakeSemanticColors light = SnakeSemanticColors(
    emergency: Color(0xFFB3261E),
    onEmergency: Color(0xFFFFFFFF),
    emergencyContainer: Color(0xFFFFDAD6),
    onEmergencyContainer: Color(0xFF410002),
    emergencyText: Color(0xFFB3261E),
    caution: Color(0xFFFFE08A),
    onCaution: Color(0xFF3D2E00),
    cautionText: Color(0xFF6B4E00),
    infoContainer: Color(0xFFD6EEF8),
    onInfoContainer: Color(0xFF073B52),
  );

  static const SnakeSemanticColors dark = SnakeSemanticColors(
    emergency: Color(0xFFFFB4AB),
    onEmergency: Color(0xFF690005),
    emergencyContainer: Color(0xFF93000A),
    onEmergencyContainer: Color(0xFFFFDAD6),
    emergencyText: Color(0xFFFFB4AB),
    caution: Color(0xFFFFD27A),
    onCaution: Color(0xFF3F2A00),
    cautionText: Color(0xFFFFD27A),
    infoContainer: Color(0xFF004D66),
    onInfoContainer: Color(0xFFBFE9FF),
  );

  @override
  SnakeSemanticColors copyWith({
    Color? emergency,
    Color? onEmergency,
    Color? emergencyContainer,
    Color? onEmergencyContainer,
    Color? emergencyText,
    Color? caution,
    Color? onCaution,
    Color? cautionText,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return SnakeSemanticColors(
      emergency: emergency ?? this.emergency,
      onEmergency: onEmergency ?? this.onEmergency,
      emergencyContainer: emergencyContainer ?? this.emergencyContainer,
      onEmergencyContainer: onEmergencyContainer ?? this.onEmergencyContainer,
      emergencyText: emergencyText ?? this.emergencyText,
      caution: caution ?? this.caution,
      onCaution: onCaution ?? this.onCaution,
      cautionText: cautionText ?? this.cautionText,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  SnakeSemanticColors lerp(ThemeExtension<SnakeSemanticColors>? other, double t) {
    if (other is! SnakeSemanticColors) return this;
    return SnakeSemanticColors(
      emergency: Color.lerp(emergency, other.emergency, t)!,
      onEmergency: Color.lerp(onEmergency, other.onEmergency, t)!,
      emergencyContainer:
          Color.lerp(emergencyContainer, other.emergencyContainer, t)!,
      onEmergencyContainer:
          Color.lerp(onEmergencyContainer, other.onEmergencyContainer, t)!,
      emergencyText: Color.lerp(emergencyText, other.emergencyText, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      onCaution: Color.lerp(onCaution, other.onCaution, t)!,
      cautionText: Color.lerp(cautionText, other.cautionText, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
    );
  }
}

extension SnakeThemeContext on BuildContext {
  SnakeSemanticColors get snakeColors =>
      Theme.of(this).extension<SnakeSemanticColors>()!;
}

class AppTheme {
  const AppTheme._();

  static const Color seed = Color(0xFF0B4F6C);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme =
        ColorScheme.fromSeed(seedColor: seed, brightness: brightness).copyWith(
      primary: isLight ? const Color(0xFF0B4F6C) : const Color(0xFF7FD1F0),
      onPrimary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF003546),
      primaryContainer:
          isLight ? const Color(0xFFBFE9FF) : const Color(0xFF004D66),
      onPrimaryContainer:
          isLight ? const Color(0xFF001F2B) : const Color(0xFFBFE9FF),
      secondary: isLight ? const Color(0xFF0B4F6C) : const Color(0xFF7FD1F0),
      onSecondary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF003546),
      error: isLight ? const Color(0xFFB3261E) : const Color(0xFFFFB4AB),
      onError: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF690005),
      surface: isLight ? const Color(0xFFFFFBF9) : const Color(0xFF131313),
      onSurface: isLight ? const Color(0xFF1D1B1A) : const Color(0xFFE6E2DF),
      onSurfaceVariant:
          isLight ? const Color(0xFF49454F) : const Color(0xFFCAC4CF),
      outline: isLight ? const Color(0xFF79747E) : const Color(0xFF938F99),
      surfaceContainer:
          isLight ? const Color(0xFFF5F1EE) : const Color(0xFF201F1F),
      surfaceContainerLow:
          isLight ? const Color(0xFFFFF5F2) : const Color(0xFF1A1A1A),
      surfaceContainerHighest:
          isLight ? const Color(0xFFECE6E3) : const Color(0xFF2B2A2A),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
    );

    final t = base.textTheme;
    final textTheme = t
        .copyWith(
          headlineMedium: t.headlineMedium?.copyWith(
            fontSize: 28,
            height: 36 / 28,
            fontWeight: FontWeight.w700,
          ),
          headlineSmall: t.headlineSmall?.copyWith(
            fontSize: 24,
            height: 32 / 24,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: t.titleLarge?.copyWith(
            fontSize: 22,
            height: 30 / 22,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: t.titleMedium?.copyWith(
            fontSize: 18,
            height: 26 / 18,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: t.bodyLarge?.copyWith(fontSize: 18, height: 28 / 18),
          bodyMedium: t.bodyMedium?.copyWith(fontSize: 16, height: 24 / 16),
          bodySmall: t.bodySmall?.copyWith(fontSize: 14, height: 20 / 14),
          labelLarge: t.labelLarge?.copyWith(
            fontSize: 16,
            height: 20 / 16,
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outline.withValues(alpha: 0.5)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: buttonShape,
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: buttonShape,
          side: BorderSide(color: scheme.outline, width: 1.5),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium?.copyWith(
            fontSize: 13,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: scheme.onSurface,
          ),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        isLight ? SnakeSemanticColors.light : SnakeSemanticColors.dark,
      ],
    );
  }
}
