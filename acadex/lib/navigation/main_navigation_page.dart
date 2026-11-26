import 'package:flutter/material.dart';

import '../bookmark/bookmark_page.dart';
import '../dashboard/dashboard.dart';
import '../profile/profile_tab_page.dart';
import '../widgets/acadex_bottom_navigation_bar.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  final List<Widget> _pages = const [
    DashboardPage(),
    ProfileTabPage(),
    BookmarkPage(),
  ];

  @override
  void initState() {
    super.initState();
    acadexSelectedTabIndex.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: acadexSelectedTabIndex,
      builder: (context, selectedIndex, _) {
        return Scaffold(
          body: IndexedStack(index: selectedIndex, children: _pages),
          bottomNavigationBar: AcadexBottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: (index) => acadexSelectedTabIndex.value = index,
          ),
        );
      },
    );
  }
}
