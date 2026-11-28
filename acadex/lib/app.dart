import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'dashboard/dashboard.dart';
import 'profile/profile_model.dart';
import 'profile/profile_page.dart';
import 'welcomepage.dart';

class AcadexApp extends StatelessWidget {
  const AcadexApp({super.key});

  static const Color midnightNavy = Color(0xFF001744);
  static const Color powderBlue = Color(0xFFC2DEFE);
  static const Color primaryTextColor = midnightNavy;
  static const Color secondaryTextColor = Color(0xFF314A70);
  static const Color cardPrimaryTextColor = midnightNavy;
  static const Color cardSecondaryTextColor = Color(0xFF243B5C);
  static const Color cardMutedTextColor = Color(0xFF52657F);
  static const Color inputBackgroundColor = Color(0xFFF8FBFF);
  static const Color darkSurfaceDivider = Color(0x40001744);
  static const Color warningColor = Color(0xFF8000FF);

  @override
  Widget build(BuildContext context) {
    final profileBox = Hive.box<Profile>('profile');

    return MaterialApp(
      title: 'Acadex',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.light,
        colorSchemeSeed: midnightNavy,
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        dialogTheme: const DialogThemeData(
          backgroundColor: midnightNavy,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
          contentTextStyle: TextStyle(color: Colors.white, fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(36)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: powderBlue,
            foregroundColor: midnightNavy,
            minimumSize: const Size(132, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
            overlayColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: powderBlue,
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            overlayColor: Colors.transparent,
          ),
        ),
        outlinedButtonTheme: const OutlinedButtonThemeData(
          style: ButtonStyle(
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        iconButtonTheme: const IconButtonThemeData(
          style: ButtonStyle(
            overlayColor: WidgetStatePropertyAll(Colors.transparent),
          ),
        ),
        datePickerTheme: DatePickerThemeData(
          backgroundColor: powderBlue,
          headerBackgroundColor: midnightNavy,
          headerForegroundColor: Colors.white,
          dayForegroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : midnightNavy,
          ),
          dayBackgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? midnightNavy
                : Colors.transparent,
          ),
          todayForegroundColor: const WidgetStatePropertyAll(midnightNavy),
          todayBorder: const BorderSide(color: midnightNavy),
          yearForegroundColor: const WidgetStatePropertyAll(midnightNavy),
          cancelButtonStyle: TextButton.styleFrom(
            foregroundColor: midnightNavy,
          ),
          confirmButtonStyle: TextButton.styleFrom(
            foregroundColor: midnightNavy,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        timePickerTheme: const TimePickerThemeData(
          backgroundColor: midnightNavy,
          dialBackgroundColor: Color(0xFF102D5E),
          dialHandColor: powderBlue,
          dialTextColor: Colors.white,
          hourMinuteColor: Color(0xFF102D5E),
          hourMinuteTextColor: Colors.white,
          dayPeriodColor: Color(0xFF102D5E),
          dayPeriodTextColor: Colors.white,
          entryModeIconColor: Colors.white,
          helpTextStyle: TextStyle(color: Colors.white),
          cancelButtonStyle: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(Colors.white),
          ),
          confirmButtonStyle: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(powderBlue),
            foregroundColor: WidgetStatePropertyAll(midnightNavy),
          ),
        ),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: midnightNavy,
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        datePickerTheme: DatePickerThemeData(
          backgroundColor: powderBlue,
          headerBackgroundColor: midnightNavy,
          headerForegroundColor: Colors.white,
          dayForegroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : midnightNavy,
          ),
          dayBackgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? midnightNavy
                : Colors.transparent,
          ),
          todayForegroundColor: const WidgetStatePropertyAll(midnightNavy),
          todayBorder: const BorderSide(color: midnightNavy),
          yearForegroundColor: const WidgetStatePropertyAll(midnightNavy),
          cancelButtonStyle: TextButton.styleFrom(
            foregroundColor: midnightNavy,
          ),
          confirmButtonStyle: TextButton.styleFrom(
            foregroundColor: midnightNavy,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        timePickerTheme: const TimePickerThemeData(
          backgroundColor: midnightNavy,
          dialBackgroundColor: Color(0xFF102D5E),
          dialHandColor: powderBlue,
          dialTextColor: Colors.white,
          hourMinuteColor: Color(0xFF102D5E),
          hourMinuteTextColor: Colors.white,
          dayPeriodColor: Color(0xFF102D5E),
          dayPeriodTextColor: Colors.white,
          entryModeIconColor: Colors.white,
          helpTextStyle: TextStyle(color: Colors.white),
          cancelButtonStyle: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(Colors.white),
          ),
          confirmButtonStyle: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(powderBlue),
            foregroundColor: WidgetStatePropertyAll(midnightNavy),
          ),
        ),
      ),

      themeMode: ThemeMode.system,

      home: const WelcomePage(),
    );
  }
}
