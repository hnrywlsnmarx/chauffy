import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF1B374D);
  static const field = Color(0xFFF5F6F8);
  static const hint = Color(0xFF8A949D);
  static const muted = Color(0xFF606970);
  static const attention = Color(0xFFFFF3DC);
  static const background = Color(0xFFFFFFFF);
}

abstract final class AppAssets {
  static const driverIllustration = 'assets/images/driver.png';
  static const poppinsLicense = 'assets/fonts/poppins/OFL.txt';
}

const _fontFamily = 'Poppins';
const _fieldRadius = BorderRadius.all(Radius.circular(16));

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: AppColors.background,
    surface: AppColors.background,
    onSurface: AppColors.primary,
  );
  final base = ThemeData(
    colorScheme: scheme,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: AppColors.background,
  );
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: _fieldRadius,
    borderSide: width == 0
        ? BorderSide.none
        : BorderSide(color: color, width: width),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.primary,
      displayColor: AppColors.primary,
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.field,
      hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
      prefixIconColor: AppColors.hint,
      suffixIconColor: AppColors.hint,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: border(AppColors.field, 0),
      enabledBorder: border(AppColors.field, 0),
      disabledBorder: border(AppColors.field, 0),
      focusedBorder: border(AppColors.primary, 1.5),
      errorBorder: border(scheme.error, 1),
      focusedErrorBorder: border(scheme.error, 1.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.background,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
        disabledForegroundColor: AppColors.background,
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
  );
}
