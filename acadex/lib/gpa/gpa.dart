import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import '../ui/acadex_visuals.dart';
import 'semester_model.dart';
import 'gpa_module_model.dart';
import 'grade_points.dart';
import 'semester_page.dart';

class GpaPage extends StatefulWidget {
  const GpaPage({super.key});

  @override
  State<GpaPage> createState() => _GpaPageState();
}

class _GpaPageState extends State<GpaPage> {
  void addSemester() {
    final semesterController = TextEditingController();
    final weightController = TextEditingController(text: "1.0");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Semester"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: semesterController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AcadexApp.midnightNavy),
                decoration: const InputDecoration(labelText: "Semester Number"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(color: AcadexApp.midnightNavy),
                decoration: const InputDecoration(labelText: "Weight"),
              ),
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
              final sem = int.tryParse(semesterController.text);
              final weight = double.tryParse(weightController.text);

              if (sem == null || weight == null) return;

              await Hive.box<Semester>(
                'semesters',
              ).add(Semester(semesterNo: sem, weight: weight));

              if (!mounted) return;

              Navigator.pop(context);
              setState(() {});
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semesterBox = Hive.box<Semester>('semesters');
    final moduleBox = Hive.box<GpaModule>('gpaModules');

    double overallNum = 0;
    double overallDen = 0;

    return Scaffold(
      appBar: AppBar(title: const Text("GPA")),

      floatingActionButton: AcadexGlassFab(
        onPressed: addSemester,
        tooltip: 'Add Semester',
      ),

      body: ValueListenableBuilder(
        valueListenable: semesterBox.listenable(),
        builder: (context, _, __) {
          return ValueListenableBuilder(
            valueListenable: moduleBox.listenable(),
            builder: (context, _, __) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Overall GPA Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Builder(
                        builder: (_) {
                          overallNum = 0;
                          overallDen = 0;

                          for (int i = 0; i < semesterBox.length; i++) {
                            final semester = semesterBox.getAt(i)!;
                            final semesterKey = semesterBox.keyAt(i);

                            final modules = moduleBox.values.where(
                              (m) => m.semesterKey == semesterKey && m.isGpa,
                            );

                            for (final module in modules) {
                              overallNum +=
                                  semester.weight *
                                  module.credits *
                                  gradePoints[module.grade]!;

                              overallDen += semester.weight * module.credits;
                            }
                          }

                          final cgpa = overallDen == 0
                              ? 0
                              : overallNum / overallDen;

                          return Row(
                            children: [
                              AcadexIconChip(
                                icon: Icons.analytics_rounded,
                                backgroundColor: AcadexApp.accentCyan,
                                size: 56,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Overall GPA",
                                      style: TextStyle(
                                        letterSpacing: 1.1,
                                        color: AcadexApp.cardSecondaryTextColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      cgpa.toStringAsFixed(2),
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
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  ...List.generate(semesterBox.length, (index) {
                    final semester = semesterBox.getAt(index)!;
                    final semesterKey = semesterBox.keyAt(index);

                    double num = 0;
                    double den = 0;

                    final modules = moduleBox.values.where(
                      (m) => m.semesterKey == semesterKey && m.isGpa,
                    );

                    for (final module in modules) {
                      num +=
                          semester.weight *
                          module.credits *
                          gradePoints[module.grade]!;

                      den += semester.weight * module.credits;
                    }

                    final gpa = den == 0 ? 0 : num / den;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: AcadexIconChip(
                          icon: Icons.school_rounded,
                          backgroundColor: AcadexApp.primaryBlue,
                          size: 44,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        title: Text(
                          "Semester ${semester.semesterNo}",
                          style: const TextStyle(
                            color: AcadexApp.cardPrimaryTextColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "Weight: ${semester.weight}  •  GPA: ${gpa.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: AcadexApp.cardSecondaryTextColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        trailing: PopupMenuButton(
                          iconColor: AcadexApp.midnightNavy,
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: "edit",
                              child: Text(
                                "Edit",
                                style: TextStyle(color: AcadexApp.midnightNavy),
                              ),
                            ),
                            PopupMenuItem(
                              value: "delete",
                              child: Text(
                                "Delete",
                                style: TextStyle(color: AcadexApp.midnightNavy),
                              ),
                            ),
                          ],
                          onSelected: (value) async {
                            if (value == "edit") {
                              final semesterController = TextEditingController(
                                text: semester.semesterNo.toString(),
                              );

                              final weightController = TextEditingController(
                                text: semester.weight.toString(),
                              );

                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Edit Semester"),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextField(
                                          controller: semesterController,
                                          keyboardType: TextInputType.number,
                                          style: const TextStyle(
                                            color: AcadexApp.midnightNavy,
                                          ),
                                          decoration: const InputDecoration(
                                            labelText: "Semester Number",
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        TextField(
                                          controller: weightController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          style: const TextStyle(
                                            color: AcadexApp.midnightNavy,
                                          ),
                                          decoration: const InputDecoration(
                                            labelText: "Weight",
                                          ),
                                        ),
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
                                        semester.semesterNo = int.parse(
                                          semesterController.text,
                                        );

                                        semester.weight = double.parse(
                                          weightController.text,
                                        );

                                        await semester.save();

                                        if (!mounted) return;

                                        Navigator.pop(context);
                                      },
                                      child: const Text("Save"),
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (value == "delete") {
                              final related = moduleBox.values
                                  .where((m) => m.semesterKey == semesterKey)
                                  .toList();

                              for (final m in related) {
                                await m.delete();
                              }

                              await semester.delete();
                            }
                          },
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SemesterPage(
                                semester: semester,
                                semesterKey: semesterKey as int,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
