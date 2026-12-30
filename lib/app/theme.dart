import 'package:material_ui/material_ui.dart';

/// Marka renkleri (şartname §3). Pastel tonlar metin için kullanılmaz.
class KColors {
  static const powder = Color(0xFFEAA5B5); // dekoratif vurgu
  static const rose = Color(0xFFA64D69); // birincil eylem (beyaz metinle 5,4:1)
  static const sage = Color(0xFFA8BEA0); // tamamlanma (yalnız dolgu + simge)
  static const cream = Color(0xFFFFF8F0); // arka plan
  static const cocoa = Color(0xFF493B3B); // ana metin
  static const sageDark = Color(0xFF4E6B47); // tamamlanma metni (kontrastlı)
  static const roseLight = Color(0xFFE79AB2); // koyu modda birincil
  static const darkBg = Color(0xFF1F1A1B);
  static const darkSurface = Color(0xFF2A2324);
  static const darkText = Color(0xFFF3E9E4);

  /// Nötr çalışma alanı: arayüz rengi iplik önizlemesini etkilemesin.
  static const workLight = Color(0xFFE9E7E4);
  static const workDark = Color(0xFF262626);
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = dark
      ? const ColorScheme(
          brightness: Brightness.dark,
          primary: KColors.roseLight,
          onPrimary: Color(0xFF2B0E18),
          secondary: KColors.sage,
          onSecondary: Color(0xFF1C2A18),
          tertiary: KColors.powder,
          onTertiary: Color(0xFF3A1A24),
          error: Color(0xFFFFB4AB),
          onError: Color(0xFF690005),
          errorContainer: Color(0xFF8C1D18),
          onErrorContainer: Color(0xFFF9DEDC),
          surface: KColors.darkSurface,
          onSurface: KColors.darkText,
          surfaceContainerHighest: Color(0xFF3A3233),
          outline: Color(0xFF9C8E8E),
        )
      : const ColorScheme(
          brightness: Brightness.light,
          primary: KColors.rose,
          onPrimary: Colors.white,
          secondary: KColors.sageDark,
          onSecondary: Colors.white,
          tertiary: KColors.powder,
          onTertiary: KColors.cocoa,
          error: Color(0xFFB3261E),
          onError: Colors.white,
          errorContainer: Color(0xFFF9DEDC),
          onErrorContainer: Color(0xFF410E0B),
          surface: KColors.cream,
          onSurface: KColors.cocoa,
          surfaceContainerHighest: Color(0xFFF3E6DD),
          outline: Color(0xFF8A7878),
        );
  return ThemeData(
    useMaterial3: true,
    // Pakette gelir (PDF'te de kullanılır): her platformda aynı harfler,
    // tüm TR/DE/ES/PT karakterleri, web'de indirme yok.
    fontFamily: 'NotoSans',
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? KColors.darkBg : KColors.cream,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? KColors.darkBg : KColors.cream,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: CardThemeData(
      color: dark ? KColors.darkSurface : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: dark ? const Color(0xFF3D3435) : const Color(0xFFF0DCD3)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: 20)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48))),
    chipTheme: const ChipThemeData(showCheckmark: true),
    // Varsayılan zemin ikincil renktir (koyu yeşil); biten kısım üstünde seçilmez.
    progressIndicatorTheme: ProgressIndicatorThemeData(linearTrackColor: scheme.surfaceContainerHighest),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
