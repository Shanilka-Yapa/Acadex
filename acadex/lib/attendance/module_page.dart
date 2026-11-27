import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import 'lecture_model.dart';
import 'attendance_module_model.dart';
import '../widgets/acadex_bottom_navigation_bar.dart';
import '../widgets/acadex_dialog.dart';
import '../widgets/home_back_button.dart';
import '../widgets/page_background.dart';

class ModulePage extends StatefulWidget {
  final AttendanceModule module;
  final int moduleKey;

  const ModulePage({super.key, required this.module, required this.moduleKey});

  @override
  State<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<ModulePage> {
  void addLecture() {
    DateTime? selectedDate;
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    bool attended = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AcadexDialog(
              title: const Text("Add Lecture"),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: Text(
                        selectedDate == null
                            ? "Select Date"
                            : selectedDate.toString().split(" ")[0],
                        style: const TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.calendar_today,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                          initialDate: DateTime.now(),
                        );

                        if (date != null) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),

                    ListTile(
                      title: Text(
                        startTime == null
                            ? "Start Time"
                            : startTime!.format(context),
                        style: const TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );

                        if (time != null) {
                          setDialogState(() {
                            startTime = time;
                          });
                        }
                      },
                    ),

                    ListTile(
                      title: Text(
                        endTime == null ? "End Time" : endTime!.format(context),
                        style: const TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time,
                        color: AcadexApp.midnightNavy,
                      ),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );

                        if (time != null) {
                          setDialogState(() {
                            endTime = time;
                          });
                        }
                      },
                    ),

                    SwitchListTile(
                      title: const Text(
                        "Attended",
                        style: TextStyle(color: Colors.white),
                      ),
                      value: attended,
                      activeThumbColor: AcadexApp.powderBlue,
                      onChanged: (value) {
                        setDialogState(() {
                          attended = value;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),

                ElevatedButton(
                  onPressed: () async {
                    if (selectedDate == null ||
                        startTime == null ||
                        endTime == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Select a date and both times"),
                        ),
                      );
                      return;
                    }

                    final start = DateTime(
                      selectedDate!.year,
                      selectedDate!.month,
                      selectedDate!.day,
                      startTime!.hour,
                      startTime!.minute,
                    );

                    final end = DateTime(
                      selectedDate!.year,
                      selectedDate!.month,
                      selectedDate!.day,
                      endTime!.hour,
                      endTime!.minute,
                    );

                    await Hive.box<Lecture>('lectures').add(
                      Lecture(
                        moduleKey: widget.moduleKey,
                        date: selectedDate!,
                        startTime: start,
                        endTime: end,
                        attended: attended,
                      ),
                    );

                    if (!mounted) return;

                    Navigator.pop(context);
                  },

                  child: const Text("Save"),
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
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: addLecture,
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
                child: ValueListenableBuilder(
                  valueListenable: Hive.box<Lecture>('lectures').listenable(),
                  builder: (context, box, _) {
                    final lectures = box.values
                        .where(
                          (lecture) => lecture.moduleKey == widget.moduleKey,
                        )
                        .toList();

                    double totalHours = 0;
                    double presentHours = 0;

                    for (final lecture in lectures) {
                      totalHours += lecture.durationHours;

                      if (lecture.attended) {
                        presentHours += lecture.durationHours;
                      }
                    }

                    final absentHours = totalHours - presentHours;

                    final attendance = totalHours == 0
                        ? 0
                        : (presentHours / totalHours) * 100;

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Material(
                            color: AcadexApp.powderBlue.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Attendance :",
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          "${attendance.toStringAsFixed(2)}%",
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 34,
                                            fontWeight: FontWeight.w700,
                                            height: 1.15,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          "Present Hours : ${presentHours.toStringAsFixed(1)}",
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          "Absent Hours : ${absentHours.toStringAsFixed(1)}",
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          "Total Hours : ${totalHours.toStringAsFixed(1)}",
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.fact_check_rounded,
                                    color: AcadexApp.midnightNavy,
                                    size: 44,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: lectures.isEmpty
                              ? const Center(child: Text("No lectures added"))
                              : ListView.builder(
                                  itemCount: lectures.length,
                                  itemBuilder: (context, index) {
                                    final lecture = lectures[index];

                                    return Card(
                                      color: AcadexApp.midnightNavy,
                                      surfaceTintColor: Colors.transparent,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 6,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: ListTile(
                                        title: Text(
                                          lecture.date.toString().split(" ")[0],
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "${lecture.startTime.hour.toString().padLeft(2, '0')}:${lecture.startTime.minute.toString().padLeft(2, '0')} - "
                                          "${lecture.endTime.hour.toString().padLeft(2, '0')}:${lecture.endTime.minute.toString().padLeft(2, '0')}",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        trailing: PopupMenuButton(
                                          icon: const Icon(
                                            Icons.more_vert,
                                            color: Colors.white,
                                          ),
                                          color: AcadexApp.midnightNavy,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(
                                              value: "edit",
                                              child: Text(
                                                "Edit",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),

                                            const PopupMenuItem(
                                              value: "delete",
                                              child: Text(
                                                "Delete",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],

                                          onSelected: (value) async {
                                            if (value == "delete") {
                                              await lecture.delete();
                                            }

                                            if (value == "edit") {
                                              lecture.attended =
                                                  !lecture.attended;

                                              await lecture.save();
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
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
