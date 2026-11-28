import 'package:flutter/material.dart';

final ValueNotifier<int> acadexSelectedTabIndex = ValueNotifier<int>(0);

void navigateToAcadexTab(BuildContext context, int index) {
  acadexSelectedTabIndex.value = index;
  Navigator.of(context).popUntil((route) => route.isFirst);
}

Widget buildInnerPageBottomNavigationBar(BuildContext context) {
  return AcadexBottomNavigationBar(
    currentIndex: 2,
    onTap: (index) => navigateToAcadexTab(context, index),
  );
}

class AcadexBottomNavigationBar extends StatelessWidget {
  const AcadexBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _midnightNavy = Color(0xFF001744);
  static const _powderBlue = Color(0xFFC2DEFE);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: _midnightNavy,
      selectedItemColor: _powderBlue,
      unselectedItemColor: Colors.white,
      selectedIconTheme: const IconThemeData(size: 24),
      unselectedIconTheme: const IconThemeData(size: 24),
      selectedFontSize: 12,
      unselectedFontSize: 12,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      elevation: 0,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Bookmark'),
      ],
    );
  }
}
