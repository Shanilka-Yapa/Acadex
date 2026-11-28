import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'navigation/main_navigation_page.dart';
import 'profile/profile_model.dart';
import 'profile/profile_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          final profileBox = Hive.box<Profile>('profile');
          final page = profileBox.isNotEmpty
              ? const MainNavigationPage()
              : const ProfilePage();

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => page),
          );
        },
        child: Stack(
          children: [
            // Background image
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/welcomebg.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // ACADEX title and tagline
            Positioned(
              top: 150,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  // ACADEX title
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.poppins(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                      children: const [
                        TextSpan(
                          text: 'ACA',
                          style: TextStyle(color: Color(0xFF191970)),
                        ),
                        TextSpan(
                          text: 'DEX',
                          style: TextStyle(color: Color(0xFF8000FF)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Tagline
                  Text(
                    'Your academic journey\nstarts here',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: const Color(0xFF5B7FA3),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
