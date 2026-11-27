import 'package:flutter/material.dart';

import 'acadex_bottom_navigation_bar.dart';

class HomeBackButton extends StatelessWidget {
  const HomeBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          navigateToAcadexTab(context, 0);
        }
      },
      icon: const Icon(
        Icons.arrow_back_rounded,
        color: Color(0xFF001744),
        size: 26,
      ),
      tooltip: 'Back',
    );
  }
}
