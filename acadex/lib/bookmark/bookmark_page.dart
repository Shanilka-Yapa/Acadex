import 'package:flutter/material.dart';

import '../widgets/page_background.dart';

class BookmarkPage extends StatelessWidget {
  const BookmarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: const PageBackground(
        child: Center(child: Text('No bookmarks yet')),
      ),
    );
  }
}
