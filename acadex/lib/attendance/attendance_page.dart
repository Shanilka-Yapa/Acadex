import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import 'attendance_module_model.dart';
import 'lecture_model.dart';
import 'module_page.dart';
import '../timetable/timetable_model.dart';
import '../widgets/acadex_bottom_navigation_bar.dart';
import '../widgets/acadex_dialog.dart';
import '../widgets/home_back_button.dart';
import '../widgets/page_background.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  TimetableModule? selectedTimetableModule;
  bool useOtherModule = false;

  void addModule() {
    final codeController = TextEditingController();
    final nameController = TextEditingController();

    final timetableBox = Hive.box<TimetableModule>('timetableModules');

    final attendanceBox = Hive.box<AttendanceModule>('attendance');

    final timetableModules = timetableBox.values.toList();

    TimetableModule? selectedModule;

    bool otherModule = timetableModules.isEmpty;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AcadexDialog(
              title: const Text("Add Module"),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (timetableModules.isNotEmpty)
                      DropdownButtonFormField<String>(
                        initialValue: otherModule
                            ? "other"
                            : selectedModule?.key.toString(),
                        isExpanded: true,
                        dropdownColor: AcadexApp.midnightNavy,
                        style: const TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                        hint: const Text(
                          "Select Module",
                          style: TextStyle(color: Color(0xFF9AA4B2)),
                        ),
                        selectedItemBuilder: (context) => [
                          ...timetableModules.map(
                            (module) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "${module.code} - ${module.name}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AcadexApp.midnightNavy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Other",
                              style: TextStyle(
                                color: AcadexApp.midnightNavy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        decoration: const InputDecoration(
                          hintText: "Select Module",
                          hintStyle: TextStyle(color: Color(0xFF9AA4B2)),
                        ),

                        items: [
                          ...timetableModules.map((module) {
                            return DropdownMenuItem<String>(
                              value: module.key.toString(),
                              child: Text(
                                "${module.code} - ${module.name}",
                                style: const TextStyle(color: Colors.white),
                              ),
                            );
                          }),

                          const DropdownMenuItem<String>(
                            value: "other",
                            child: Text(
                              "Other",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],

                        onChanged: (value) {
                          setDialogState(() {
                            if (value == "other") {
                              otherModule = true;
                              selectedModule = null;
                            } else {
                              otherModule = false;

                              selectedModule = timetableModules.firstWhere(
                                (module) => module.key.toString() == value,
                              );

                              codeController.text = selectedModule!.code;

                              nameController.text = selectedModule!.name;
                            }
                          });
                        },
                      ),

                    if (timetableModules.isNotEmpty) const SizedBox(height: 16),

                    if (otherModule) ...[
                      TextField(
                        controller: codeController,
                        style: const TextStyle(color: AcadexApp.midnightNavy),
                        decoration: const InputDecoration(
                          hintText: "Module Code",
                          hintStyle: TextStyle(color: Color(0xFF9AA4B2)),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextField(
                        controller: nameController,
                        style: const TextStyle(color: AcadexApp.midnightNavy),
                        decoration: const InputDecoration(
                          hintText: "Module Name",
                          hintStyle: TextStyle(color: Color(0xFF9AA4B2)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),

                ElevatedButton(
                  onPressed: () async {
                    String code;
                    String name;

                    if (otherModule) {
                      code = codeController.text.trim();
                      name = nameController.text.trim();

                      if (code.isEmpty || name.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Enter a module code and name"),
                          ),
                        );
                        return;
                      }
                    } else {
                      if (selectedModule == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Select a module or choose Other"),
                          ),
                        );
                        return;
                      }
                      code = selectedModule!.code;
                      name = selectedModule!.name;
                    }

                    await attendanceBox.add(
                      AttendanceModule(moduleCode: code, moduleName: name),
                    );

                    if (!mounted) return;

                    Navigator.pop(context);
                    setState(() {});
                  },
                  child: const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<AttendanceModule>('attendance');
    final lectureBox = Hive.box<Lecture>('lectures');

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: addModule,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: buildInnerPageBottomNavigationBar(context),
      body: PageBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: HomeBackButton(),
              ),
              Expanded(
                child: box.isEmpty
                    ? const Center(child: Text("No modules added"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),

                        itemCount: box.length,

                        itemBuilder: (context, index) {
                          final module = box.getAt(index)!;

                          double totalHours = 0;
                          double presentHours = 0;

                          final lectures = lectureBox.values
                              .where(
                                (lecture) =>
                                    lecture.moduleKey == box.keyAt(index),
                              )
                              .toList();

                          for (var lecture in lectures) {
                            totalHours += lecture.durationHours;

                            if (lecture.attended) {
                              presentHours += lecture.durationHours;
                            }
                          }

                          final percentage = totalHours == 0
                              ? 0
                              : (presentHours / totalHours) * 100;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: AcadexApp.powderBlue.withValues(
                                alpha: 0.85,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: Text(
                                  module.moduleCode,
                                  style: GoogleFonts.poppins(
                                    color: AcadexApp.midnightNavy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),

                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      module.moduleName,
                                      style: GoogleFonts.poppins(
                                        color: AcadexApp.midnightNavy,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      "Attendance: ${percentage.toStringAsFixed(1)}%",
                                      style: GoogleFonts.poppins(
                                        color: AcadexApp.midnightNavy,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    Text(
                                      "${presentHours.toStringAsFixed(1)} / "
                                      "${totalHours.toStringAsFixed(1)} Hours",
                                      style: GoogleFonts.poppins(
                                        color: AcadexApp.midnightNavy,
                                      ),
                                    ),
                                  ],
                                ),

                                trailing: PopupMenuButton(
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: AcadexApp.midnightNavy,
                                  ),
                                  color: AcadexApp.midnightNavy,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: "edit",
                                      child: Text(
                                        "Edit",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),

                                    const PopupMenuItem(
                                      value: "delete",
                                      child: Text(
                                        "Delete",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],

                                  onSelected: (value) async {
                                    if (value == "delete") {
                                      final lectureBox = Hive.box<Lecture>(
                                        'lectures',
                                      );

                                      for (final lecture in lectureBox.values) {
                                        if (lecture.moduleKey ==
                                            box.keyAt(index)) {
                                          await lecture.delete();
                                        }
                                      }

                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => AcadexDialog(
                                          title: const Text("Delete Module?"),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context, false);
                                              },
                                              child: const Text("Cancel"),
                                            ),

                                            ElevatedButton(
                                              onPressed: () {
                                                Navigator.pop(context, true);
                                              },
                                              child: const Text("Delete"),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        await module.delete();

                                        setState(() {});
                                      }

                                      setState(() {});
                                    }

                                    if (value == "edit") {
                                      final codeController =
                                          TextEditingController(
                                            text: module.moduleCode,
                                          );

                                      final nameController =
                                          TextEditingController(
                                            text: module.moduleName,
                                          );

                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AcadexDialog(
                                            title: const Text("Edit Module"),

                                            content: SingleChildScrollView(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  TextField(
                                                    controller: codeController,
                                                    style: const TextStyle(
                                                      color: AcadexApp
                                                          .midnightNavy,
                                                    ),
                                                    decoration:
                                                        const InputDecoration(
                                                          hintText:
                                                              "Module Code",
                                                          hintStyle: TextStyle(
                                                            color: Color(
                                                              0xFF9AA4B2,
                                                            ),
                                                          ),
                                                        ),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  TextField(
                                                    controller: nameController,
                                                    style: const TextStyle(
                                                      color: AcadexApp
                                                          .midnightNavy,
                                                    ),
                                                    decoration:
                                                        const InputDecoration(
                                                          hintText:
                                                              "Module Name",
                                                          hintStyle: TextStyle(
                                                            color: Color(
                                                              0xFF9AA4B2,
                                                            ),
                                                          ),
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            actions: [
                                              ElevatedButton(
                                                onPressed: () async {
                                                  module.moduleCode =
                                                      codeController.text;

                                                  module.moduleName =
                                                      nameController.text;

                                                  await module.save();

                                                  if (!mounted) return;

                                                  Navigator.pop(context);

                                                  setState(() {});
                                                },

                                                child: const Text("Save"),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    }
                                  },
                                ),

                                onTap: () {
                                  Navigator.push(
                                    context,

                                    MaterialPageRoute(
                                      builder: (_) => ModulePage(
                                        module: module,

                                        moduleKey: box.keyAt(index) as int,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
