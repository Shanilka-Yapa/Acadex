import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import '../widgets/acadex_dialog.dart';
import '../widgets/page_background.dart';

class BookmarkPage extends StatefulWidget {
  const BookmarkPage({super.key});

  @override
  State<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends State<BookmarkPage> {
  static const _noteColors = [
    Color(0xFFFFF1B8),
    Color(0xFFC2DEFE),
    Color(0xFFE8DDF8),
    Color(0xFFDDF2E5),
  ];

  Box<String> get _notes => Hive.box<String>('quickNotes');

  Future<void> _editNote({dynamic key, String? initialText}) async {
    final controller = TextEditingController(text: initialText ?? '');
    final isEditing = key != null;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AcadexDialog(
        title: Text(isEditing ? 'Edit Note' : 'Quick Note'),
        content: SingleChildScrollView(
          child: TextField(
            controller: controller,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            style: const TextStyle(color: AcadexApp.midnightNavy),
            decoration: const InputDecoration(
              hintText: 'Write a quick note...',
              hintStyle: TextStyle(color: Color(0xFF9AA4B2)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Write something for your note')),
                );
                return;
              }

              if (isEditing) {
                await _notes.put(key, text);
              } else {
                await _notes.add(text);
              }

              if (!mounted) return;
              Navigator.pop(dialogContext);
            },
            child: Text(isEditing ? 'Save' : 'Add Note'),
          ),
        ],
      ),
    );

    controller.dispose();
  }

  Future<void> _deleteNote(dynamic key) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AcadexDialog(
        title: const Text('Delete Note?'),
        content: const Text('This note will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _notes.delete(key);
    }
  }

  Widget _emptyNotes() {
    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.sticky_note_2_outlined,
            color: Color(0xFF5F83AA),
            size: 38,
          ),
          const SizedBox(height: 12),
          const Text(
            'No notes yet',
            style: TextStyle(
              color: AcadexApp.midnightNavy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add a quick note to keep important ideas close.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AcadexApp.secondaryTextColor.withValues(alpha: 0.9),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _noteCard(String note, dynamic key, int index) {
    return Material(
      color: _noteColors[index % _noteColors.length],
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _editNote(key: key, initialText: note),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.push_pin_rounded,
                    color: AcadexApp.midnightNavy,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'Quick Note',
                      style: TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Note actions',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                    icon: const Icon(
                      Icons.more_vert,
                      color: AcadexApp.midnightNavy,
                    ),
                    color: AcadexApp.midnightNavy,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onSelected: (action) {
                      if (action == 'edit') {
                        _editNote(key: key, initialText: note);
                      } else {
                        _deleteNote(key);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(
                          'Edit',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Text(
                  note,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AcadexApp.midnightNavy,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editNote(),
        backgroundColor: AcadexApp.midnightNavy,
        foregroundColor: Colors.white,
        tooltip: 'Add quick note',
        child: const Icon(Icons.add),
      ),
      body: PageBackground(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: AcadexApp.midnightNavy,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bookmarks',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your saved academic essentials',
                      style: TextStyle(
                        color: AcadexApp.powderBlue,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  color: const Color(0xCCF2F7FC),
                  child: ValueListenableBuilder<Box<String>>(
                    valueListenable: _notes.listenable(),
                    builder: (context, notes, _) {
                      final keys = notes.keys.toList();

                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: const BoxDecoration(
                                    color: AcadexApp.powderBlue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.bookmark_border_rounded,
                                    color: AcadexApp.midnightNavy,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'All Saved',
                                  style: TextStyle(
                                    color: AcadexApp.midnightNavy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${notes.length} items',
                                  style: const TextStyle(
                                    color: Color(0xFF5F83AA),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Text(
                                'Notes',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AcadexApp.midnightNavy,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: notes.isEmpty
                                ? Center(child: _emptyNotes())
                                : GridView.builder(
                                    padding: const EdgeInsets.all(14),
                                    itemCount: keys.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithMaxCrossAxisExtent(
                                          maxCrossAxisExtent: 280,
                                          mainAxisExtent: 190,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12,
                                        ),
                                    itemBuilder: (context, index) {
                                      final key = keys[index];
                                      final note = notes.get(key);
                                      if (note == null) {
                                        return const SizedBox.shrink();
                                      }
                                      return _noteCard(note, key, index);
                                    },
                                  ),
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
    );
  }
}
