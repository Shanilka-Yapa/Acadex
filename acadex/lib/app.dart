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
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: midnightNavy,
        useMaterial3: true,
      ),

      themeMode: ThemeMode.system,

      home: const WelcomePage(),
    );
  }
}
