import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import '../ui/acadex_visuals.dart';
import 'semester_model.dart';
import 'gpa_module_model.dart';
import 'grade_points.dart';

class SemesterPage extends StatefulWidget {
  final Semester semester;
  final int semesterKey;

  const SemesterPage({
    super.key,
    required this.semester,
    required this.semesterKey,
  });

  @override
  State<SemesterPage> createState() => _SemesterPageState();
}

class _SemesterPageState extends State<SemesterPage> {
  final moduleBox = Hive.box<GpaModule>('gpaModules');

  void addModule() {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final creditController = TextEditingController();

    String grade = "A";
    bool isGpa = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Add Module"),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    TextField(
                      controller: codeController,
                      style: const TextStyle(color: AcadexApp.midnightNavy),
                      decoration: const InputDecoration(
                        labelText: "Module Code",
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: AcadexApp.midnightNavy),
                      decoration: const InputDecoration(
                        labelText: "Module Name",
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: creditController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AcadexApp.midnightNavy),
                      decoration: const InputDecoration(labelText: "Credits"),
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField(
                      initialValue: grade,
                      style: const TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      dropdownColor: AcadexApp.inputBackgroundColor,
                      iconEnabledColor: AcadexApp.midnightNavy,
                      items: gradePoints.keys
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e,
                                style: const TextStyle(
                                  color: AcadexApp.midnightNavy,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          grade = value!;
                        });
                      },
                      decoration: const InputDecoration(labelText: "Grade"),
                    ),

                    SwitchListTile(
                      title: const Text(
                        "Include in GPA",
                        style: TextStyle(
                          color: AcadexApp.midnightNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: isGpa,
                      onChanged: (value) {
                        setDialogState(() {
                          isGpa = value;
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
                    final credits = double.tryParse(creditController.text);

                    if (codeController.text.isEmpty ||
                        nameController.text.isEmpty ||
                        credits == null) {
                      return;
                    }

                    await moduleBox.add(
                      GpaModule(
                        semesterKey: widget.semesterKey,

                        moduleCode: codeController.text,

                        moduleName: nameController.text,

                        credits: credits,

                        grade: grade,

                        isGpa: isGpa,
                      ),
                    );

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
      },
    );
  }

  double calculateGpa() {
    double num = 0;
    double den = 0;

    final modules = moduleBox.values.where(
      (m) => m.semesterKey == widget.semesterKey && m.isGpa,
    );

    for (final module in modules) {
      num +=
          widget.semester.weight * module.credits * gradePoints[module.grade]!;

      den += widget.semester.weight * module.credits;
    }

    return den == 0 ? 0 : num / den;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Semester ${widget.semester.semesterNo}")),

      floatingActionButton: AcadexGlassFab(
        onPressed: addModule,
        tooltip: 'Add Module',
      ),

      body: ValueListenableBuilder(
        valueListenable: moduleBox.listenable(),

        builder: (context, box, _) {
          final modules = box.values
              .where((m) => m.semesterKey == widget.semesterKey)
              .toList();

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),

                child: Padding(
                  padding: const EdgeInsets.all(22),

                  child: Row(
                    children: [
                      AcadexIconChip(
                        icon: Icons.auto_graph_rounded,
                        backgroundColor: AcadexApp.secondaryPurple,
                        size: 56,
                        borderRadius: BorderRadius.circular(18),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Semester GPA",
                              style: TextStyle(
                                letterSpacing: 1.0,
                                color: AcadexApp.cardSecondaryTextColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              calculateGpa().toStringAsFixed(2),
                              style: const TextStyle(
                                color: AcadexApp.midnightNavy,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: modules.isEmpty
                    ? const AcadexEmptyState(
                        icon: Icons.book_outlined,
                        title: "No modules added",
                      )
                    : ListView.builder(
                        itemCount: modules.length,

                        itemBuilder: (context, index) {
                          final module = modules[index];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),

                            child: ListTile(
                              leading: AcadexIconChip(
                                icon: Icons.menu_book_rounded,
                                backgroundColor: AcadexApp.accentCyan,
                                size: 42,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              title: Text(
                                module.moduleCode,
                                style: const TextStyle(
                                  color: AcadexApp.cardPrimaryTextColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),

                              subtitle: Text(
                                "${module.moduleName}\n"
                                "${module.credits} Credits | ${module.grade}",
                                style: const TextStyle(
                                  color: AcadexApp.cardSecondaryTextColor,
                                  fontSize: 13,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              trailing: PopupMenuButton<String>(
                                iconColor: AcadexApp.midnightNavy,
                                onSelected: (value) async {
                                  if (value == "delete") {
                                    await module.delete();
                                    return;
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

                                    final creditController =
                                        TextEditingController(
                                          text: module.credits.toString(),
                                        );

                                    String grade = module.grade;
                                    bool isGpa = module.isGpa;

                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return StatefulBuilder(
                                          builder: (context, setDialogState) {
                                            return AlertDialog(
                                          title: const Text("Edit Module"),

                                          content: SingleChildScrollView(
                                            child: Column(
                                              mainAxisSize:
                                                  MainAxisSize.min,
                                              children: [
                                                TextField(
                                                  controller:
                                                      codeController,
                                                  style: const TextStyle(
                                                    color: AcadexApp.midnightNavy,
                                                  ),
                                                  decoration:
                                                      const InputDecoration(
                                                        labelText:
                                                            "Module Code",
                                                      ),
                                                ),
                                                const SizedBox(height: 14),

                                                TextField(
                                                  controller:
                                                      nameController,
                                                  style: const TextStyle(
                                                    color: AcadexApp.midnightNavy,
                                                  ),
                                                  decoration:
                                                      const InputDecoration(
                                                        labelText:
                                                            "Module Name",
                                                      ),
                                                ),
                                                const SizedBox(height: 14),

                                                TextField(
                                                  controller:
                                                      creditController,
                                                  keyboardType:
                                                      const TextInputType.numberWithOptions(
                                                        decimal: true,
                                                      ),
                                                  style: const TextStyle(
                                                    color: AcadexApp.midnightNavy,
                                                  ),
                                                  decoration:
                                                      const InputDecoration(
                                                        labelText:
                                                            "Credits",
                                                      ),
                                                ),
                                                const SizedBox(height: 14),

                                                DropdownButtonFormField<
                                                  String
                                                >(
                                                  initialValue: grade,
                                                  style: const TextStyle(
                                                    color: AcadexApp.midnightNavy,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  dropdownColor: AcadexApp.inputBackgroundColor,
                                                  iconEnabledColor: AcadexApp.midnightNavy,
                                                  items: gradePoints.keys
                                                      .map(
                                                        (g) =>
                                                            DropdownMenuItem(
                                                              value: g,
                                                              child: Text(
                                                                g,
                                                                style: const TextStyle(
                                                                  color: AcadexApp.midnightNavy,
                                                                ),
                                                              ),
                                                            ),
                                                      )
                                                      .toList(),
                                                  onChanged: (value) {
                                                    setDialogState(() {
                                                      grade = value!;
                                                    });
                                                  },
                                                  decoration:
                                                      const InputDecoration(
                                                        labelText: "Grade",
                                                      ),
                                                ),

                                                SwitchListTile(
                                                  title: const Text(
                                                    "Include in GPA",
                                                    style: TextStyle(
                                                      color: AcadexApp.midnightNavy,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                  value: isGpa,
                                                  onChanged: (value) {
                                                    setDialogState(() {
                                                      isGpa = value;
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
                                                    final credits =
                                                        double.tryParse(
                                                          creditController.text,
                                                        );

                                                    if (credits == null) return;

                                                    module.moduleCode =
                                                        codeController.text;

                                                    module.moduleName =
                                                        nameController.text;

                                                    module.credits = credits;

                                                    module.grade = grade;

                                                    module.isGpa = isGpa;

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
                                      },
                                    );
                                  }
                                },

                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: "edit",
                                    child: Text("Edit"),
                                  ),
                                  PopupMenuItem(
                                    value: "delete",
                                    child: Text("Delete"),
                                  ),
                                ],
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
    );
  }
}
