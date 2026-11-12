import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import '../ui/acadex_visuals.dart';
import 'timetable_model.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  int? selectedSemester;
  int selectedDay = DateTime.now().weekday - 1;

  @override
  void initState() {
    super.initState();
    loadTimetable();
  }

  Future<void> loadTimetable() async {
    final box = Hive.box<TimetableModule>('timetableModules');

    if (box.isEmpty) return;

    final semesters =
        box.values.map((module) => module.semesterNo).toSet().toList()..sort();

    if (semesters.isNotEmpty) {
      setState(() {
        selectedSemester = semesters.last;
      });
    }
  }

  final days = const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final moduleColors = const [
    AcadexApp.powderBlue,
    AcadexApp.sunflowerYellow,
    AcadexApp.midnightNavy,
  ];

  String formatTime(DateTime time) {
    return TimeOfDay.fromDateTime(time).format(context);
  }

  void selectSemester() {
    final controller = TextEditingController(
      text: selectedSemester?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Semester'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: AcadexApp.midnightNavy),
          decoration: const InputDecoration(labelText: 'Semester Number'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text);

              if (value == null || value <= 0) return;

              setState(() {
                selectedSemester = value;
                selectedDay = 0;
              });

              Navigator.pop(context);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void addModule() {
    if (selectedSemester == null) {
      selectSemester();
      return;
    }

    final codeController = TextEditingController();
    final nameController = TextEditingController();

    final box = Hive.box<TimetableModule>('timetableModules');

    final color = moduleColors[box.length % moduleColors.length];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add Module - Semester $selectedSemester'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeController,
              style: const TextStyle(color: AcadexApp.midnightNavy),
              decoration: const InputDecoration(labelText: 'Module Code'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              style: const TextStyle(color: AcadexApp.midnightNavy),
              decoration: const InputDecoration(labelText: 'Module Name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = codeController.text.trim();
              final name = nameController.text.trim();

              if (code.isEmpty || name.isEmpty) return;

              await box.add(
                TimetableModule(
                  semesterNo: selectedSemester!,
                  code: code,
                  name: name,
                  colorValue: color.toARGB32(),
                ),
              );

              if (!mounted) return;

              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void editModule(TimetableModule module) {
    final codeController = TextEditingController(text: module.code);

    final nameController = TextEditingController(text: module.name);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Module'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeController,
              style: const TextStyle(color: AcadexApp.midnightNavy),
              decoration: const InputDecoration(labelText: 'Module Code'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              style: const TextStyle(color: AcadexApp.midnightNavy),
              decoration: const InputDecoration(labelText: 'Module Name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = codeController.text.trim();
              final name = nameController.text.trim();

              if (code.isEmpty || name.isEmpty) return;

              module.code = code;
              module.name = name;

              await module.save();

              if (!mounted) return;

              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> deleteModule(TimetableModule module) async {
    final slotBox = Hive.box<TimetableSlot>('timetableSlots');

    final moduleKey = module.key as int;

    final relatedSlots = slotBox.values
        .where((slot) => slot.moduleKey == moduleKey)
        .toList();

    for (final slot in relatedSlots) {
      await slot.delete();
    }

    await module.delete();

    setState(() {});
  }

  Future<TimeOfDay?> pickTime(TimeOfDay initialTime) {
    return showAcadexTimePicker(context: context, initialTime: initialTime);
  }

  DateTime timeToDateTime(TimeOfDay time) {
    final now = DateTime.now();

    return DateTime(now.year, now.month, now.day, time.hour, time.minute);
  }

  bool hasConflict({
    required int moduleKey,
    required String day,
    required DateTime start,
    required DateTime end,
    int? editingSlotKey,
  }) {
    final slotBox = Hive.box<TimetableSlot>('timetableSlots');

    final moduleBox = Hive.box<TimetableModule>('timetableModules');

    for (final slot in slotBox.values) {
      if (editingSlotKey != null && slot.key == editingSlotKey) {
        continue;
      }

      if (slot.day != day) continue;

      final slotModule = moduleBox.get(slot.moduleKey);

      if (slotModule == null) continue;

      if (slotModule.semesterNo != selectedSemester) {
        continue;
      }

      final overlaps =
          start.isBefore(slot.endTime) && end.isAfter(slot.startTime);

      if (overlaps) {
        return true;
      }
    }

    return false;
  }

  Future<void> addSlot() async {
    if (selectedSemester == null) {
      selectSemester();
      return;
    }

    final moduleBox = Hive.box<TimetableModule>('timetableModules');

    final slotBox = Hive.box<TimetableSlot>('timetableSlots');

    final modules = moduleBox.values
        .where((module) => module.semesterNo == selectedSemester)
        .toList();

    if (modules.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Add modules first')));
      return;
    }

    TimetableModule selectedModule = modules.first;

    String selectedDayName = days[selectedDay];

    TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);

    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Class'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<TimetableModule>(
                      initialValue: selectedModule,
                      isExpanded: true,
                      style: const TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      dropdownColor: AcadexApp.inputBackgroundColor,
                      iconEnabledColor: AcadexApp.midnightNavy,
                      decoration: const InputDecoration(labelText: 'Module'),
                      items: modules.map((module) {
                        return DropdownMenuItem(
                          value: module,
                          child: Text(
                            '${module.code} - ${module.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AcadexApp.midnightNavy,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedModule = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: selectedDayName,
                      style: const TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      dropdownColor: AcadexApp.inputBackgroundColor,
                      iconEnabledColor: AcadexApp.midnightNavy,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: days.map((day) {
                        return DropdownMenuItem(
                          value: day,
                          child: Text(
                            day,
                            style: const TextStyle(
                              color: AcadexApp.midnightNavy,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedDayName = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    ListTile(
                      title: const Text(
                        'Start Time',
                        style: TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        startTime.format(context),
                        style: const TextStyle(
                          color: AcadexApp.cardSecondaryTextColor,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final picked = await pickTime(startTime);

                        if (picked == null) return;

                        setDialogState(() {
                          startTime = picked;
                        });
                      },
                    ),

                    ListTile(
                      title: const Text(
                        'End Time',
                        style: TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        endTime.format(context),
                        style: const TextStyle(
                          color: AcadexApp.cardSecondaryTextColor,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final picked = await pickTime(endTime);

                        if (picked == null) return;

                        setDialogState(() {
                          endTime = picked;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final start = timeToDateTime(startTime);

                    final end = timeToDateTime(endTime);

                    if (!end.isAfter(start)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('End time must be after start time'),
                        ),
                      );
                      return;
                    }

                    if (hasConflict(
                      moduleKey: selectedModule.key as int,
                      day: selectedDayName,
                      start: start,
                      end: end,
                    )) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'This time conflicts with another class',
                          ),
                        ),
                      );
                      return;
                    }

                    await slotBox.add(
                      TimetableSlot(
                        moduleKey: selectedModule.key as int,
                        day: selectedDayName,
                        startTime: start,
                        endTime: end,
                      ),
                    );

                    if (!mounted) return;

                    Navigator.pop(context);

                    setState(() {
                      selectedDay = days.indexOf(selectedDayName);
                    });
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> editSlot(TimetableSlot slot) async {
    final moduleBox = Hive.box<TimetableModule>('timetableModules');

    final modules = moduleBox.values
        .where((module) => module.semesterNo == selectedSemester)
        .toList();

    if (modules.isEmpty) return;

    TimetableModule selectedModule =
        moduleBox.get(slot.moduleKey) ?? modules.first;

    String selectedDayName = slot.day;

    TimeOfDay startTime = TimeOfDay.fromDateTime(slot.startTime);

    TimeOfDay endTime = TimeOfDay.fromDateTime(slot.endTime);

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Class'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<TimetableModule>(
                      initialValue: selectedModule,
                      isExpanded: true,
                      style: const TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      dropdownColor: AcadexApp.inputBackgroundColor,
                      iconEnabledColor: AcadexApp.midnightNavy,
                      decoration: const InputDecoration(labelText: 'Module'),
                      items: modules.map((module) {
                        return DropdownMenuItem(
                          value: module,
                          child: Text(
                            '${module.code} - ${module.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AcadexApp.midnightNavy,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedModule = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: selectedDayName,
                      style: const TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      dropdownColor: AcadexApp.inputBackgroundColor,
                      iconEnabledColor: AcadexApp.midnightNavy,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: days.map((day) {
                        return DropdownMenuItem(
                          value: day,
                          child: Text(
                            day,
                            style: const TextStyle(
                              color: AcadexApp.midnightNavy,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedDayName = value;
                        });
                      },
                    ),

                    ListTile(
                      title: const Text(
                        'Start Time',
                        style: TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        startTime.format(context),
                        style: const TextStyle(
                          color: AcadexApp.cardSecondaryTextColor,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final picked = await pickTime(startTime);

                        if (picked == null) return;

                        setDialogState(() {
                          startTime = picked;
                        });
                      },
                    ),

                    ListTile(
                      title: const Text(
                        'End Time',
                        style: TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        endTime.format(context),
                        style: const TextStyle(
                          color: AcadexApp.cardSecondaryTextColor,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final picked = await pickTime(endTime);

                        if (picked == null) return;

                        setDialogState(() {
                          endTime = picked;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final start = timeToDateTime(startTime);

                    final end = timeToDateTime(endTime);

                    if (!end.isAfter(start)) {
                      return;
                    }

                    if (hasConflict(
                      moduleKey: selectedModule.key as int,
                      day: selectedDayName,
                      start: start,
                      end: end,
                      editingSlotKey: slot.key as int,
                    )) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'This time conflicts with another class',
                          ),
                        ),
                      );
                      return;
                    }

                    slot.moduleKey = selectedModule.key as int;
                    slot.day = selectedDayName;
                    slot.startTime = start;
                    slot.endTime = end;

                    await slot.save();

                    if (!mounted) return;

                    Navigator.pop(context);

                    setState(() {
                      selectedDay = days.indexOf(selectedDayName);
                    });
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteSlot(TimetableSlot slot) async {
    await slot.delete();
    setState(() {});
  }

  Widget moduleCard(TimetableModule module) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            AcadexIconChip(
              icon: Icons.book_rounded,
              backgroundColor: Color(module.colorValue),
              size: 38,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    module.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AcadexApp.cardPrimaryTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    module.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AcadexApp.cardSecondaryTextColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              iconColor: AcadexApp.midnightNavy,
              iconSize: 20,
              splashRadius: 0.1,
              padding: EdgeInsets.zero,
              onSelected: (value) {
                if (value == 'edit') {
                  editModule(module);
                }

                if (value == 'delete') {
                  deleteModule(module);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit', style: TextStyle(color: AcadexApp.midnightNavy, fontWeight: FontWeight.w600)),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: AcadexApp.midnightNavy, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget slotCard(TimetableSlot slot, TimetableModule module) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: AcadexIconChip(
          icon: Icons.schedule_rounded,
          backgroundColor: Color(module.colorValue),
          size: 42,
          borderRadius: BorderRadius.circular(14),
        ),
        title: Text(
          module.code,
          style: const TextStyle(
            color: AcadexApp.cardPrimaryTextColor,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              module.name,
              style: const TextStyle(
                color: AcadexApp.cardSecondaryTextColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatTime(slot.startTime)} - ${formatTime(slot.endTime)}',
              style: const TextStyle(
                color: AcadexApp.midnightNavy,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          iconColor: AcadexApp.midnightNavy,
          splashRadius: 0.1,
          onSelected: (value) {
            if (value == 'edit') {
              editSlot(slot);
            }

            if (value == 'delete') {
              deleteSlot(slot);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'edit',
              child: Text('Edit', style: TextStyle(color: AcadexApp.midnightNavy, fontWeight: FontWeight.w600)),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text('Delete', style: TextStyle(color: AcadexApp.midnightNavy, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moduleBox = Hive.box<TimetableModule>('timetableModules');

    final slotBox = Hive.box<TimetableSlot>('timetableSlots');

    final modules = selectedSemester == null
        ? <TimetableModule>[]
        : moduleBox.values
              .where((module) => module.semesterNo == selectedSemester)
              .toList();

    final selectedDayName = days[selectedDay];

    final slots =
        selectedSemester == null
              ? <TimetableSlot>[]
              : slotBox.values.where((slot) {
                  final module = moduleBox.get(slot.moduleKey);

                  return module != null &&
                      module.semesterNo == selectedSemester &&
                      slot.day == selectedDayName;
                }).toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timetable'),
        actions: [
          IconButton(onPressed: selectSemester, icon: const Icon(Icons.school)),
        ],
      ),

      floatingActionButton: selectedSemester == null
          ? null
          : AcadexGlassFab(onPressed: addSlot, tooltip: 'Add Time Slot'),

      body: selectedSemester == null
          ? AcadexEmptyState(
              icon: Icons.school_rounded,
              title: 'Select Semester',
              action: ElevatedButton.icon(
                onPressed: selectSemester,
                icon: const Icon(Icons.school_rounded),
                label: const Text('Select Semester'),
              ),
            )
          : ValueListenableBuilder(
              valueListenable: moduleBox.listenable(),
              builder: (context, _, __) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: AcadexSectionHeader(
                        title: 'Semester $selectedSemester',
                        action: AcadexGlassButton(
                          onPressed: addModule,
                          icon: Icons.add,
                          label: 'Module',
                        ),
                      ),
                    ),

                    if (modules.isNotEmpty)
                      SizedBox(
                        height: 72,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: modules.length,
                          itemBuilder: (context, index) {
                            return SizedBox(
                              width: 200,
                              child: moduleCard(modules[index]),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 8),

                    SizedBox(
                      height: 52,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: days.length,
                        itemBuilder: (context, index) {
                          final isSelected = selectedDay == index;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(
                                days[index],
                                style: TextStyle(
                                  color: isSelected
                                      ? AcadexApp.midnightNavy
                                      : AcadexApp.powderBlue,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: AcadexApp.sunflowerYellow,
                              backgroundColor: const Color(0xFF0F263E),
                              side: BorderSide(
                                color: isSelected
                                    ? AcadexApp.sunflowerYellow
                                    : const Color(0x4DB0D4E8),
                                width: 1,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  selectedDay = index;
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),

                    const Divider(color: AcadexApp.darkSurfaceDivider),

                    Expanded(
                      child: slots.isEmpty
                          ? AcadexEmptyState(
                              icon: Icons.event_busy_rounded,
                              title: 'No classes on $selectedDayName',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: slots.length,
                              itemBuilder: (context, index) {
                                final slot = slots[index];

                                final module = moduleBox.get(slot.moduleKey);

                                if (module == null) {
                                  return const SizedBox();
                                }

                                return slotCard(slot, module);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
