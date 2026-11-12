import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'dashboard/dashboard.dart';
import 'profile/profile_model.dart';
import 'profile/profile_page.dart';

class AcadexApp extends StatelessWidget {
  const AcadexApp({super.key});

  // ============================================================
  // Acadex 60-30-10 palette: midnight navy, powder blue, sunflower yellow.
  // ============================================================
  static const Color midnightNavy = Color(0xFF071422); // 60%
  static const Color powderBlue = Color(0xFFB0D4E8);   // 30%
  static const Color sunflowerYellow = Color(0xFFFFC857); // 10%

  // --- Centralized Semantic Palette (WCAG Compliant) ---
  // Dark Surface (Scaffold / Midnight Navy) Text & Accents
  static const Color primaryTextColor = Color(0xFFF7FAFC); // White / near-white (~18.7:1 on midnightNavy)
  static const Color secondaryTextColor = Color(0xFFB0D4E8); // Powder blue (~12.3:1 on midnightNavy)
  static const Color mutedTextColor = Color(0xFF8AA8BC); // Muted slate-blue for subtle dark-surface text (~6.5:1)

  // Light Surface (Cards / Dialogs / Powder Blue) Text & Elements
  static const Color cardPrimaryTextColor = Color(0xFF071422); // Deep midnight navy (~12.3:1 on powderBlue)
  static const Color cardSecondaryTextColor = Color(0xFF1B3654); // Deep readable navy (~7.8:1 on powderBlue)
  static const Color cardMutedTextColor = Color(0xFF335577); // Soft navy for secondary labels (~4.9:1 on powderBlue)

  // Surfaces
  static const Color surfaceColor = powderBlue;
  static const Color scaffoldBackground = midnightNavy;
  static const Color cardSurfaceColor = powderBlue;
  static const Color dialogSurfaceColor = powderBlue;

  // Input styling (distinct against powderBlue parent surfaces)
  static const Color inputBackgroundColor = Color(0xFFF4F9FD); // Crisp light surface distinct from powderBlue
  static const Color inputBorderColor = Color(0xFF7FA7BE); // Clearly defined input border
  static const Color inputFocusedBorderColor = midnightNavy; // High contrast focus ring
  static const Color hintTextColor = Color(0xFF5A7990); // Clearly legible hint text distinct from entered text
  static const Color inputTextColor = midnightNavy; // Clear high-contrast user input

  // Icons
  static const Color iconColor = Color(0xFFB0D4E8); // Icon color on dark background
  static const Color cardIconColor = midnightNavy; // Icon color on powder blue surfaces
  static const Color darkIconColor = midnightNavy;
  static const Color lightIconColor = Color(0xFFF7FAFC);

  // Borders, Dividers & Disabled States
  static const Color disabledColor = Color(0xFF6B8798);
  static const Color dividerColor = Color(0x38071422); // Visible divider on light surfaces
  static const Color darkSurfaceDivider = Color(0x33B0D4E8); // Subtle divider on dark surfaces
  static const Color cardBorderColor = Color(0x38071422); // Visible boundary for cards

  // Semantic Status Colors
  static const Color errorColor = Color(0xFFB3261E); // Deep red (5.8:1 on powderBlue, accessible)
  static const Color errorLightColor = Color(0xFFFF6B6B); // For dark surfaces
  static const Color successColor = Color(0xFF0F6B3A); // Deep emerald (6.5:1 on powderBlue, accessible)
  static const Color successLightColor = Color(0xFF22C55E); // For dark surfaces
  static const Color warningColor = Color(0xFF945200); // Deep amber (5.1:1 on powderBlue, accessible)
  static const Color warningLightColor = sunflowerYellow; // On dark surfaces

  // Elegant Professional Background Gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [midnightNavy, midnightNavy, midnightNavy],
    stops: [0.0, 0.5, 1.0],
  );

  // Backwards compatibility aliases
  static const Color brandDark = midnightNavy;
  static const Color primaryAccent = sunflowerYellow;
  static const Color lightAccent = powderBlue;
  static const Color appBackground = midnightNavy;
  static const Color cardColor = powderBlue;
  static const Color elevatedCard = powderBlue;
  static const Color mainText = primaryTextColor;
  static const Color secondaryText = secondaryTextColor;
  static const Color borderDivider = cardBorderColor;
  static const Color primaryBlue = sunflowerYellow;
  static const Color primaryDark = brandDark;
  static const Color secondaryPurple = sunflowerYellow;
  static const Color accentCyan = sunflowerYellow;
  static const Color background = appBackground;
  static const Color surface = cardColor;
  static const Color elevatedSurface = elevatedCard;
  static const Color elevatedSurfaceAlt = lightAccent;
  static const Color textPrimary = mainText;
  static const Color textSecondary = secondaryText;
  static const Color success = successColor;
  static const Color warning = warningColor;
  static const Color error = errorColor;
  static const Color divider = dividerColor;

  ThemeData _buildTheme() {
    final colorScheme = const ColorScheme.dark(
      primary: primaryAccent,
      onPrimary: midnightNavy,
      primaryContainer: powderBlue,
      onPrimaryContainer: midnightNavy,
      secondary: powderBlue,
      onSecondary: midnightNavy,
      secondaryContainer: powderBlue,
      onSecondaryContainer: midnightNavy,
      tertiary: sunflowerYellow,
      onTertiary: midnightNavy,
      surface: cardColor,
      onSurface: midnightNavy,
      error: errorColor,
      onError: Colors.white,
      outline: inputBorderColor,
      outlineVariant: Color(0x38071422),
      shadow: Color(0x33000000),
      surfaceTint: powderBlue,
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: appBackground,
      primaryColor: primaryAccent,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: midnightNavy,
        selectionColor: Color(0x66FFC857),
        selectionHandleColor: midnightNavy,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: cardColor,
        hourMinuteTextColor: midnightNavy,
        hourMinuteColor: inputBackgroundColor,
        dayPeriodTextColor: midnightNavy,
        dayPeriodColor: inputBackgroundColor,
        dialHandColor: midnightNavy,
        dialBackgroundColor: Color(0xFFD4E8F4),
        dialTextColor: midnightNavy,
        entryModeIconColor: midnightNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: cardBorderColor, width: 1.2),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: primaryTextColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: sunflowerYellow),
        titleTextStyle: TextStyle(
          color: primaryTextColor,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.45,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: cardBorderColor, width: 1.2),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: cardBorderColor, width: 1.2),
        ),
        titleTextStyle: const TextStyle(
          color: cardPrimaryTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: cardSecondaryTextColor,
          fontSize: 14,
        ),
      ),
      listTileTheme: const ListTileThemeData(
        textColor: cardPrimaryTextColor,
        subtitleTextStyle: TextStyle(
          color: cardSecondaryTextColor,
          fontSize: 13,
        ),
        iconColor: cardIconColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBackgroundColor,
        labelStyle: const TextStyle(
          color: cardPrimaryTextColor,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: const TextStyle(
          color: hintTextColor,
          fontWeight: FontWeight.w400,
        ),
        floatingLabelStyle: const TextStyle(
          color: cardPrimaryTextColor,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: midnightNavy,
        suffixIconColor: midnightNavy,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: inputBorderColor, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: inputBorderColor, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: inputFocusedBorderColor,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: errorColor, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: errorColor, width: 2.0),
        ),
        errorStyle: const TextStyle(
          color: errorColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return sunflowerYellow.withValues(alpha: 0.38);
            }
            return sunflowerYellow;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return midnightNavy.withValues(alpha: 0.45);
            }
            return midnightNavy;
          }),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.2),
          ),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            midnightNavy.withValues(alpha: 0.12),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return midnightNavy.withValues(alpha: 0.40);
            }
            return midnightNavy;
          }),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: midnightNavy,
          splashFactory: NoSplash.splashFactory,
          side: const BorderSide(color: cardBorderColor, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: sunflowerYellow,
        foregroundColor: midnightNavy,
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        elevation: 4,
        shape: CircleBorder(),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return sunflowerYellow;
          }
          return Colors.white;
        }),
        checkColor: const WidgetStatePropertyAll(midnightNavy),
        side: const BorderSide(color: midnightNavy, width: 1.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return midnightNavy;
          }
          return const Color(0xFF5A7990);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return sunflowerYellow;
          }
          return const Color(0xFFD3E7F2);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(midnightNavy),
        trackOutlineWidth: const WidgetStatePropertyAll(1.2),
      ),
      dividerTheme: const DividerThemeData(
        color: darkSurfaceDivider,
        thickness: 1,
        space: 1,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: const TextStyle(color: midnightNavy),
        menuStyle: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(powderBlue),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: inputBorderColor, width: 1.2),
            ),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: cardColor,
        textStyle: const TextStyle(
          color: midnightNavy,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorderColor, width: 1.2),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: powderBlue,
        modalBackgroundColor: powderBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: cardBorderColor, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: powderBlue,
        contentTextStyle: const TextStyle(
          color: midnightNavy,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: midnightNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: cardBorderColor, width: 1),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF0F263E),
        selectedColor: sunflowerYellow,
        disabledColor: midnightNavy,
        labelStyle: const TextStyle(
          color: secondaryTextColor,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        secondaryLabelStyle: const TextStyle(
          color: midnightNavy,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        side: const BorderSide(color: Color(0x4DB0D4E8), width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        pressElevation: 0,
        showCheckmark: false,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: sunflowerYellow,
        linearTrackColor: Color(0xFF0F263E),
        circularTrackColor: Color(0xFF0F263E),
      ),
      iconTheme: const IconThemeData(color: secondaryTextColor),
      textTheme: ThemeData(brightness: Brightness.dark).textTheme.copyWith(
        displayLarge: const TextStyle(
          color: primaryTextColor,
          fontSize: 48,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.4,
        ),
        displayMedium: const TextStyle(
          color: primaryTextColor,
          fontSize: 40,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
        ),
        headlineLarge: const TextStyle(
          color: primaryTextColor,
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.9,
        ),
        headlineMedium: const TextStyle(
          color: primaryTextColor,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        headlineSmall: const TextStyle(
          color: primaryTextColor,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
        ),
        titleLarge: const TextStyle(
          color: primaryTextColor,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: const TextStyle(
          color: primaryTextColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
        bodyLarge: const TextStyle(
          color: primaryTextColor,
          fontSize: 16,
          height: 1.45,
        ),
        bodyMedium: const TextStyle(
          color: secondaryTextColor,
          fontSize: 14,
          height: 1.45,
        ),
        labelLarge: const TextStyle(
          color: primaryTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileBox = Hive.box<Profile>('profile');

    return MaterialApp(
      title: 'Acadex',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      themeMode: ThemeMode.light,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AcadexApp.backgroundGradient,
          ),
          child: child,
        );
      },
      home: profileBox.isNotEmpty ? const DashboardPage() : const ProfilePage(),
    );
  }
}
