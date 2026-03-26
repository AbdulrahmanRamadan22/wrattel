import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Cairo',
    scaffoldBackgroundColor: AppColors.backgroundColor,
    colorScheme: _colorScheme,
    textTheme: AppTextStyles.textTheme,
    appBarTheme: _appBarTheme,
    bottomNavigationBarTheme: _bottomNavTheme,
    bottomSheetTheme: _bottomSheetTheme,
    cardTheme: _cardTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    outlinedButtonTheme: _outlinedButtonTheme,
    textButtonTheme: _textButtonTheme,
    inputDecorationTheme: _inputDecorationTheme,
    dividerTheme: _dividerTheme,
    iconTheme: _iconTheme,
    listTileTheme: _listTileTheme,
    chipTheme: _chipTheme,
    dialogTheme: _dialogTheme,
    snackBarTheme: _snackBarTheme,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(), // تأثير التلاشي والصعود الهادئ
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(), // سلايد الآيفون الافتراضي
      },
    ),
  );

  // ─── Color Scheme ───────────────────────────────────────────────────────

    /// AppBar theme
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.textOnPrimary,
      elevation: 0,
      toolbarHeight: AppDimensions.appBarHeight,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),

      titleTextStyle: AppTextStyles.titleLarge.copyWith(
        color: AppColors.textOnPrimary,
        fontFamily: "Cairo",
      ),
      iconTheme: IconThemeData(
        color: AppColors.iconOnPrimary,
        size: AppDimensions.iconM,
      ),
    ),
  static ColorScheme get _colorScheme => ColorScheme.fromSeed(
    seedColor: AppColors.primaryColor,
    brightness: Brightness.light,
    primary: AppColors.primaryColor,
    secondary: AppColors.secondaryColor,
    tertiary: AppColors.accentColor,
    error: AppColors.errorColor,
    surface: AppColors.surfaceColor,
    surfaceContainerHighest: AppColors.backgroundColor,
  );

  // ─── AppBar ─────────────────────────────────────────────────────────────

  static const AppBarTheme _appBarTheme = AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    toolbarHeight: AppDimensions.appBarHeight,
    titleTextStyle: AppTextStyles.titleLarge,
    iconTheme: IconThemeData(
      color: AppColors.iconPrimary,
      size: AppDimensions.iconM,
    ),
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // ─── Bottom Navigation Bar ───────────────────────────────────────────────

  static const BottomNavigationBarThemeData _bottomNavTheme =
      BottomNavigationBarThemeData(
        backgroundColor: AppColors.backgroundColor,
        selectedItemColor: AppColors.primaryColor,
        unselectedItemColor: AppColors.iconSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedLabelStyle: AppTextStyles.labelSmall,
        unselectedLabelStyle: AppTextStyles.labelSmall,
        selectedIconTheme: IconThemeData(
          size: AppDimensions.bottomNavIconSelected,
          color: AppColors.primaryColor,
        ),
        unselectedIconTheme: IconThemeData(
          size: AppDimensions.bottomNavIconUnselected,
          color: AppColors.iconSecondary,
        ),
      );

  // ─── Bottom Sheet ────────────────────────────────────────────────────────

  static const BottomSheetThemeData _bottomSheetTheme = BottomSheetThemeData(
    backgroundColor: AppColors.backgroundColor,
    modalBackgroundColor: AppColors.backgroundColor,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
  );

  // ─── Card ────────────────────────────────────────────────────────────────

  static CardThemeData get _cardTheme => CardThemeData(
    color: AppColors.backgroundColor,
    elevation: 0,
    shadowColor: Colors.transparent,
    margin: EdgeInsets.all(AppDimensions.cardMargin),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
    ),
  );

  // ─── Buttons ─────────────────────────────────────────────────────────────

  static final _buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppDimensions.radiusS),
  );

  // ── الجزء اللي محتاج تعدله في AppTheme ──

  static ElevatedButtonThemeData get _elevatedButtonTheme =>
      ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(AppColors.primaryColor),
          foregroundColor: WidgetStateProperty.all(Colors.white),
          surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
          shadowColor: WidgetStateProperty.all(Colors.transparent),
          elevation: WidgetStateProperty.all(0),
          minimumSize: WidgetStateProperty.all(
            Size(0, AppDimensions.buttonHeightM),
          ),
          overlayColor: WidgetStateProperty.all(
            Colors.white.withValues(alpha: 0.1),
          ),
        ),
      );

  static OutlinedButtonThemeData get _outlinedButtonTheme =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryColor,
          minimumSize: Size(0, AppDimensions.buttonHeightM),
          textStyle: AppTextStyles.buttonMedium,
          shape: _buttonShape,
          side: BorderSide(
            color: AppColors.primaryColor,
            width: AppDimensions.borderMedium,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: AppDimensions.buttonPaddingHL,
            vertical: AppDimensions.buttonPaddingVM,
          ),
        ),
      );

  static TextButtonThemeData get _textButtonTheme => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primaryColor,
      textStyle: AppTextStyles.buttonMedium,
      shape: _buttonShape,
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.buttonPaddingHM,
        vertical: AppDimensions.buttonPaddingVS,
      ),
    ),
  );

  // ─── Input Decoration ────────────────────────────────────────────────────

  static OutlineInputBorder _inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        borderSide: BorderSide(color: color, width: width),
      );

  static InputDecorationTheme get _inputDecorationTheme => InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surfaceColor,
    labelStyle: AppTextStyles.bodyMedium,
    hintStyle: AppTextStyles.hint,
    errorStyle: AppTextStyles.error,
    prefixIconColor: AppColors.iconSecondary,
    suffixIconColor: AppColors.iconSecondary,
    contentPadding: EdgeInsets.symmetric(
      horizontal: AppDimensions.inputPaddingH,
      vertical: AppDimensions.inputPaddingV,
    ),
    border: _inputBorder(AppColors.borderColor, AppDimensions.borderNormal),
    enabledBorder: _inputBorder(
      AppColors.borderColor,
      AppDimensions.borderNormal,
    ),
    focusedBorder: _inputBorder(
      AppColors.borderFocusColor,
      AppDimensions.borderThick,
    ),
    errorBorder: _inputBorder(AppColors.errorColor, AppDimensions.borderNormal),
    focusedErrorBorder: _inputBorder(
      AppColors.errorColor,
      AppDimensions.borderThick,
    ),
  );

  // ─── Divider ─────────────────────────────────────────────────────────────

  static DividerThemeData get _dividerTheme => DividerThemeData(
    color: AppColors.dividerColor,
    thickness: AppDimensions.dividerThickness,
    space: AppDimensions.dividerThickness,
    indent: AppDimensions.dividerIndent,
    endIndent: AppDimensions.dividerIndent,
  );

  // ─── Icon ────────────────────────────────────────────────────────────────

  static const IconThemeData _iconTheme = IconThemeData(
    color: AppColors.iconPrimary,
    size: AppDimensions.iconM,
  );

  // ─── List Tile ───────────────────────────────────────────────────────────

  static ListTileThemeData get _listTileTheme => ListTileThemeData(
    iconColor: AppColors.iconPrimary,
    textColor: AppColors.textPrimaryColor,
    titleTextStyle: AppTextStyles.bodyMedium,
    subtitleTextStyle: AppTextStyles.bodySmall,
    contentPadding: EdgeInsets.symmetric(
      horizontal: AppDimensions.paddingM,
      vertical: AppDimensions.paddingS,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
    ),
  );

  // ─── Chip ────────────────────────────────────────────────────────────────

  static ChipThemeData get _chipTheme => ChipThemeData(
    backgroundColor: AppColors.surfaceColor,
    deleteIconColor: AppColors.iconSecondary,
    disabledColor: AppColors.disabledColor,
    selectedColor: AppColors.primaryColor.withValues(alpha: 0.2),
    secondarySelectedColor: AppColors.secondaryColor.withValues(alpha: 0.2),
    labelStyle: AppTextStyles.labelMedium,
    secondaryLabelStyle: AppTextStyles.labelMedium,
    brightness: Brightness.light,
    padding: EdgeInsets.all(AppDimensions.paddingS),
    labelPadding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingS),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
    ),
  );

  // ─── Dialog ──────────────────────────────────────────────────────────────

  static DialogThemeData get _dialogTheme => DialogThemeData(
    backgroundColor: AppColors.surfaceElevated,
    elevation: AppDimensions.elevationHigh,
    titleTextStyle: AppTextStyles.headlineSmall,
    contentTextStyle: AppTextStyles.bodyMedium,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusL),
    ),
  );

  // ─── Snackbar ────────────────────────────────────────────────────────────

  static SnackBarThemeData get _snackBarTheme => SnackBarThemeData(
    backgroundColor: AppColors.textPrimaryColor,
    contentTextStyle: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
    ),
  );
}
