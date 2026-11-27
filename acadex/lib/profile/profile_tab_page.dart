import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import '../gpa/gpa.dart';
import '../widgets/acadex_dialog.dart';
import '../widgets/page_background.dart';
import 'profile_model.dart';

class ProfileTabPage extends StatelessWidget {
  const ProfileTabPage({super.key});

  Future<void> _editProfile(
    BuildContext context,
    Box<Profile> profileBox,
    Profile? profile,
  ) async {
    final controller = TextEditingController(text: profile?.name ?? '');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AcadexDialog(
        title: const Text('Edit Profile'),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AcadexApp.midnightNavy),
          decoration: const InputDecoration(
            hintText: 'Your name',
            hintStyle: TextStyle(color: Color(0xFF9AA4B2)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter your name')),
                );
                return;
              }

              if (profile == null) {
                await profileBox.add(Profile(name: name));
              } else {
                profile.name = name;
                await profile.save();
              }

              if (!context.mounted) return;
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();
  }

  Future<void> _showInformation(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AcadexDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _profileOption({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
  }) {
    return ListTile(
      minTileHeight: 75,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: Icon(icon, color: AcadexApp.midnightNavy, size: 23),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          color: AcadexApp.midnightNavy,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF5F83AA),
        size: 24,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileBox = Hive.box<Profile>('profile');

    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Column(
              children: [
                ValueListenableBuilder<Box<Profile>>(
                  valueListenable: profileBox.listenable(),
                  builder: (context, profiles, _) {
                    final profile = profiles.isEmpty ? null : profiles.getAt(0);

                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                      decoration: const BoxDecoration(
                        color: AcadexApp.midnightNavy,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'My Profile',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const CircleAvatar(
                            radius: 48,
                            backgroundColor: AcadexApp.powderBlue,
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: AcadexApp.midnightNavy,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            profile?.name ?? 'Student Name',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Academic Profile',
                            style: GoogleFonts.poppins(
                              color: AcadexApp.powderBlue,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xE6F2F7FC),
                    child: ValueListenableBuilder<Box<Profile>>(
                      valueListenable: profileBox.listenable(),
                      builder: (context, profiles, _) {
                        final profile = profiles.isEmpty
                            ? null
                            : profiles.getAt(0);

                        return ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: [
                            _profileOption(
                              icon: Icons.person_outline_rounded,
                              title: 'Edit Profile',
                              onTap: () =>
                                  _editProfile(context, profileBox, profile),
                            ),
                            const Divider(height: 1, color: Color(0xFFD2DFEC)),
                            _profileOption(
                              icon: Icons.school_outlined,
                              title: 'Academic Details',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const GpaPage(),
                                  ),
                                );
                              },
                            ),
                            const Divider(height: 1, color: Color(0xFFD2DFEC)),
                            _profileOption(
                              icon: Icons.settings_outlined,
                              title: 'Settings',
                              onTap: () => _showInformation(
                                context,
                                title: 'Settings',
                                message:
                                    'Acadex follows your device appearance settings.',
                              ),
                            ),
                            const Divider(height: 1, color: Color(0xFFD2DFEC)),
                            _profileOption(
                              icon: Icons.info_outline_rounded,
                              title: 'About Acadex',
                              onTap: () => _showInformation(
                                context,
                                title: 'About Acadex',
                                message:
                                    'Acadex brings your academic tools together in one place.',
                              ),
                            ),
                            const Divider(height: 1, color: Color(0xFFD2DFEC)),
                            _profileOption(
                              icon: Icons.logout_rounded,
                              title: 'Log Out',
                              onTap: null,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
