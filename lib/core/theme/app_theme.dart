import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.lightSurfaceVariant,
        onSecondaryContainer: AppColors.lightTextPrimary,
        tertiary: AppColors.tertiary,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightTextPrimary,
        surfaceContainerLow: AppColors.lightCard,
        surfaceContainer: AppColors.lightSurfaceVariant,
        surfaceContainerHigh: AppColors.lightSurfaceVariant,
        outline: AppColors.lightDivider,
        outlineVariant: AppColors.lightDivider,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.lightBg,
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.lightTextPrimary,
        displayColor: AppColors.lightTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x121B1F3B)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 66,
        titleSpacing: 20,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: AppTypography.displayStyle(
          color: AppColors.lightTextPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      navigationBarTheme: _navigationBarTheme(
        AppColors.lightSurface,
        AppColors.lightTextSecondary,
      ),
      dialogTheme: _dialogTheme(
        AppColors.lightSurface,
        AppColors.lightTextPrimary,
      ),
      bottomSheetTheme: _bottomSheetTheme(
        AppColors.lightSurface,
        AppColors.lightDivider,
      ),
      inputDecorationTheme: _inputTheme(
        AppColors.lightTextPrimary,
        AppColors.lightTextSecondary,
        AppColors.lightSurface,
        AppColors.lightDivider,
      ),
      snackBarTheme: _snackBarTheme(AppColors.lightTextPrimary, Colors.white),
      listTileTheme: _listTileTheme(AppColors.lightTextPrimary),
      switchTheme: _switchTheme(Brightness.light),
      sliderTheme: _sliderTheme(Brightness.light),
      chipTheme: _chipTheme(
        AppColors.lightTextPrimary,
        AppColors.lightSurfaceVariant,
        AppColors.lightDivider,
      ),
      iconButtonTheme: _iconButtonTheme,
      filledButtonTheme: _filledButtonTheme,
      textButtonTheme: _textButtonTheme,
      segmentedButtonTheme: _segmentedButtonTheme(
        AppColors.lightSurfaceVariant,
        AppColors.lightTextSecondary,
        AppColors.lightSurface,
        AppColors.lightTextPrimary,
      ),
      datePickerTheme: _datePickerTheme(AppColors.lightSurface),
      timePickerTheme: _timePickerTheme(AppColors.lightSurface),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.lightTextSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTypography.uiStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.45)),
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTypography.uiStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightDivider,
        thickness: 1,
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.darkSurfaceVariant,
        onSecondaryContainer: AppColors.darkTextPrimary,
        tertiary: AppColors.tertiary,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkTextPrimary,
        surfaceContainerLow: AppColors.darkCard,
        surfaceContainer: AppColors.darkSurfaceVariant,
        surfaceContainerHigh: AppColors.darkSurfaceVariant,
        outline: AppColors.darkDivider,
        outlineVariant: AppColors.darkDivider,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.darkBg,
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.darkTextPrimary,
        displayColor: AppColors.darkTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0x18FFFFFF)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 66,
        titleSpacing: 20,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: AppTypography.displayStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      navigationBarTheme: _navigationBarTheme(
        AppColors.darkSurface,
        AppColors.darkTextSecondary,
      ),
      dialogTheme: _dialogTheme(
        AppColors.darkSurface,
        AppColors.darkTextPrimary,
      ),
      bottomSheetTheme: _bottomSheetTheme(
        AppColors.darkSurface,
        AppColors.darkDivider,
      ),
      inputDecorationTheme: _inputTheme(
        AppColors.darkTextPrimary,
        AppColors.darkTextSecondary,
        AppColors.darkCard,
        AppColors.darkDivider,
      ),
      snackBarTheme: _snackBarTheme(
        AppColors.darkTextPrimary,
        AppColors.darkBg,
      ),
      listTileTheme: _listTileTheme(AppColors.darkTextPrimary),
      switchTheme: _switchTheme(Brightness.dark),
      sliderTheme: _sliderTheme(Brightness.dark),
      chipTheme: _chipTheme(
        AppColors.darkTextPrimary,
        AppColors.darkCard,
        AppColors.darkDivider,
      ),
      iconButtonTheme: _iconButtonTheme,
      filledButtonTheme: _filledButtonTheme,
      textButtonTheme: _textButtonTheme,
      segmentedButtonTheme: _segmentedButtonTheme(
        AppColors.darkSurface,
        AppColors.darkTextSecondary,
        AppColors.darkSurfaceVariant,
        AppColors.darkTextPrimary,
      ),
      datePickerTheme: _datePickerTheme(AppColors.darkSurface),
      timePickerTheme: _timePickerTheme(AppColors.darkSurface),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.darkTextSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTypography.uiStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryLight,
          side: BorderSide(
            color: AppColors.primaryLight.withValues(alpha: 0.45),
          ),
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: AppTypography.uiStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkDivider,
        thickness: 1,
      ),
    );
  }

  static NavigationBarThemeData _navigationBarTheme(
    Color background,
    Color muted,
  ) => NavigationBarThemeData(
    height: 70,
    elevation: 0,
    backgroundColor: background,
    indicatorColor: AppColors.primary.withValues(alpha: .13),
    indicatorShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => AppTypography.uiStyle(
        color:
            states.contains(WidgetState.selected) ? AppColors.primary : muted,
        fontSize: 11,
        fontWeight:
            states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
      ),
    ),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color:
            states.contains(WidgetState.selected) ? AppColors.primary : muted,
        size: 22,
      ),
    ),
  );

  static DialogThemeData _dialogTheme(Color background, Color foreground) =>
      DialogThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(
            color: foreground.withValues(alpha: 0.08),
          ),
        ),
        titleTextStyle: AppTypography.displayStyle(
          color: foreground,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      );

  static BottomSheetThemeData _bottomSheetTheme(
    Color background,
    Color handleColor,
  ) => BottomSheetThemeData(
    backgroundColor: background,
    modalBackgroundColor: background,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    modalElevation: 0,
    showDragHandle: true,
    dragHandleColor: handleColor,
    dragHandleSize: const Size(38, 4),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
  );

  static InputDecorationTheme _inputTheme(
    Color foreground,
    Color muted,
    Color fill,
    Color border,
  ) => InputDecorationTheme(
    filled: true,
    fillColor: fill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    labelStyle: AppTypography.uiStyle(
      fontSize: 14,
      color: muted,
      fontWeight: FontWeight.w600,
    ),
    hintStyle: AppTypography.uiStyle(
      fontSize: 14,
      color: muted.withValues(alpha: 0.75),
      fontWeight: FontWeight.w500,
    ),
    prefixIconColor: muted,
    suffixIconColor: muted,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.error),
    ),
  );

  static SnackBarThemeData _snackBarTheme(Color background, Color foreground) =>
      SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: background,
        elevation: 4,
        contentTextStyle: AppTypography.uiStyle(
          fontSize: 13.5,
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      );

  static ListTileThemeData _listTileTheme(Color foreground) =>
      ListTileThemeData(
        textColor: foreground,
        iconColor: AppColors.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minTileHeight: 54,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );

  static SwitchThemeData _switchTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected)
                ? Colors.white
                : (isDark ? const Color(0xFF94A3B8) : Colors.white),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : (isDark
                    ? const Color(0xFF243447)
                    : const Color(0xFFDAD3C8)),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      trackOutlineWidth: const WidgetStatePropertyAll(0),
    );
  }

  static SliderThemeData _sliderTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SliderThemeData(
      trackHeight: 6,
      activeTrackColor: AppColors.primary,
      inactiveTrackColor:
          isDark ? const Color(0xFF223247) : const Color(0xFFE3DCD1),
      thumbColor: AppColors.primary,
      overlayColor: AppColors.primary.withValues(alpha: 0.14),
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: 10,
        elevation: 2,
      ),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
      tickMarkShape: SliderTickMarkShape.noTickMark,
      showValueIndicator: ShowValueIndicator.never,
    );
  }

  static ChipThemeData _chipTheme(
    Color foreground,
    Color background,
    Color border,
  ) => ChipThemeData(
    backgroundColor: background,
    selectedColor: AppColors.primary.withValues(alpha: .14),
    checkmarkColor: AppColors.primary,
    side: BorderSide(color: border.withValues(alpha: 0.7)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    labelStyle: AppTypography.uiStyle(
      fontSize: 13,
      color: foreground,
      fontWeight: FontWeight.w700,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
  );

  static final IconButtonThemeData _iconButtonTheme = IconButtonThemeData(
    style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
  );

  static final FilledButtonThemeData _filledButtonTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: AppTypography.uiStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  static final TextButtonThemeData _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: AppTypography.uiStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  static SegmentedButtonThemeData _segmentedButtonTheme(
    Color trackBg,
    Color muted,
    Color activePillBg,
    Color activeText,
  ) => SegmentedButtonThemeData(
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? AppColors.primary : trackBg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? Colors.white : muted,
      ),
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color:
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : activeText.withValues(alpha: 0.08),
        ),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textStyle: WidgetStatePropertyAll(
        AppTypography.uiStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
  );

  static DatePickerThemeData _datePickerTheme(Color background) =>
      DatePickerThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        headerBackgroundColor: AppColors.primary,
        headerForegroundColor: Colors.white,
        dayShape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

  static TimePickerThemeData _timePickerTheme(Color background) =>
      TimePickerThemeData(
        backgroundColor: background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        hourMinuteShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        dayPeriodShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      );
}
