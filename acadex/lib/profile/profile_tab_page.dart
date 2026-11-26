import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'profile_model.dart';
import '../widgets/page_background.dart';

class ProfileTabPage extends StatelessWidget {
  const ProfileTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = Hive.box<Profile>('profile').getAt(0);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: PageBackground(
        child: Center(child: Text(profile?.name ?? 'No profile found')),
      ),
    );
  }
}
