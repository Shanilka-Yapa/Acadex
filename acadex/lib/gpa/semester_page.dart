import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../app.dart';
import 'semester_model.dart';
import 'gpa_module_model.dart';
import 'grade_points.dart';
import '../widgets/acadex_bottom_navigation_bar.dart';
import '../widgets/acadex_dialog.dart';
import '../widgets/home_back_button.dart';
import '../widgets/page_background.dart';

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

    String? grade;
    bool isGpa = true;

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
                    const SizedBox(height: 12),
                    TextField(
                      controller: creditController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AcadexApp.midnightNavy),
                      decoration: const InputDecoration(
                        hintText: "Credits",
                        hintStyle: TextStyle(color: Color(0xFF9AA4B2)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: grade,
                      isExpanded: true,
                      dropdownColor: AcadexApp.midnightNavy,
                      style: const TextStyle(
                        color: AcadexApp.midnightNavy,
                        fontWeight: FontWeight.w600,
                      ),
                      hint: const Text(
                        "Select grade",
                        style: TextStyle(color: Color(0xFF9AA4B2)),
                      ),
                      selectedItemBuilder: (context) => gradePoints.keys
                          .map(
                            (value) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                value,
                                style: const TextStyle(
                                  color: AcadexApp.midnightNavy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      items: gradePoints.keys
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(
                                value,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() {
                          grade = value;
                        });
                      },
                      decoration: const InputDecoration(),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        "Include in GPA",
                        style: TextStyle(color: Colors.white),
                      ),
                      value: isGpa,
                      activeThumbColor: AcadexApp.powderBlue,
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
                        credits == null ||
                        grade == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Enter module details, credits, and select a grade",
                          ),
                        ),
                      );
                      return;
                    }

                    await moduleBox.add(
                      GpaModule(
                        semesterKey: widget.semesterKey,

                        moduleCode: codeController.text,

                        moduleName: nameController.text,

                        credits: credits,

                        grade: grade!,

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
                child: ValueListenableBuilder(
                  valueListenable: moduleBox.listenable(),

                  builder: (context, box, _) {
                    final modules = box.values
                        .where((m) => m.semesterKey == widget.semesterKey)
                        .toList();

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
                                          "Semester GPA :",
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          calculateGpa().toStringAsFixed(2),
                                          style: GoogleFonts.poppins(
                                            color: AcadexApp.midnightNavy,
                                            fontSize: 38,
                                            fontWeight: FontWeight.w700,
                                            height: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.school_rounded,
                                    color: AcadexApp.midnightNavy,
                                    size: 44,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: modules.isEmpty
                              ? const Center(child: Text("No modules added"))
                              : ListView.builder(
                                  itemCount: modules.length,

                                  itemBuilder: (context, index) {
                                    final module = modules[index];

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
                                          module.moduleCode,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "${module.moduleName}\n"
                                          "${module.credits} Credits | Grade ${module.grade}",
                                          style: const TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        trailing: PopupMenuButton<String>(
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
                                                    text: module.credits
                                                        .toString(),
                                                  );

                                              String grade = module.grade;
                                              bool isGpa = module.isGpa;

                                              showDialog(
                                                context: context,
                                                builder: (context) {
                                                  return StatefulBuilder(
                                                    builder: (context, setDialogState) {
                                                      return AcadexDialog(
                                                        title: const Text(
                                                          "Edit Module",
                                                        ),

                                                        content: SingleChildScrollView(
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              TextField(
                                                                controller:
                                                                    codeController,
                                                                style: const TextStyle(
                                                                  color: AcadexApp
                                                                      .midnightNavy,
                                                                ),
                                                                decoration: const InputDecoration(
                                                                  hintText:
                                                                      "Module Code",
                                                                  hintStyle: TextStyle(
                                                                    color: Color(
                                                                      0xFF9AA4B2,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 12,
                                                              ),
                                                              TextField(
                                                                controller:
                                                                    nameController,
                                                                style: const TextStyle(
                                                                  color: AcadexApp
                                                                      .midnightNavy,
                                                                ),
                                                                decoration: const InputDecoration(
                                                                  hintText:
                                                                      "Module Name",
                                                                  hintStyle: TextStyle(
                                                                    color: Color(
                                                                      0xFF9AA4B2,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 12,
                                                              ),
                                                              TextField(
                                                                controller:
                                                                    creditController,
                                                                style: const TextStyle(
                                                                  color: AcadexApp
                                                                      .midnightNavy,
                                                                ),
                                                                keyboardType:
                                                                    const TextInputType.numberWithOptions(
                                                                      decimal:
                                                                          true,
                                                                    ),
                                                                decoration: const InputDecoration(
                                                                  hintText:
                                                                      "Credits",
                                                                  hintStyle: TextStyle(
                                                                    color: Color(
                                                                      0xFF9AA4B2,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 12,
                                                              ),
                                                              DropdownButtonFormField<
                                                                String
                                                              >(
                                                                initialValue:
                                                                    grade,
                                                                isExpanded:
                                                                    true,
                                                                dropdownColor:
                                                                    AcadexApp
                                                                        .midnightNavy,
                                                                style: const TextStyle(
                                                                  color: AcadexApp
                                                                      .midnightNavy,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                                selectedItemBuilder: (context) => gradePoints
                                                                    .keys
                                                                    .map(
                                                                      (
                                                                        value,
                                                                      ) => Align(
                                                                        alignment:
                                                                            Alignment.centerLeft,
                                                                        child: Text(
                                                                          value,
                                                                          style: const TextStyle(
                                                                            color:
                                                                                AcadexApp.midnightNavy,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    )
                                                                    .toList(),
                                                                items: gradePoints
                                                                    .keys
                                                                    .map(
                                                                      (
                                                                        g,
                                                                      ) => DropdownMenuItem(
                                                                        value:
                                                                            g,
                                                                        child: Text(
                                                                          g,
                                                                          style: const TextStyle(
                                                                            color:
                                                                                Colors.white,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    )
                                                                    .toList(),
                                                                onChanged: (value) {
                                                                  setDialogState(() {
                                                                    if (value !=
                                                                        null) {
                                                                      grade =
                                                                          value;
                                                                    }
                                                                  });
                                                                },
                                                                decoration:
                                                                    const InputDecoration(),
                                                              ),
                                                              const SizedBox(
                                                                height: 8,
                                                              ),
                                                              SwitchListTile(
                                                                contentPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                title: const Text(
                                                                  "Include in GPA",
                                                                  style: TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                ),
                                                                value: isGpa,
                                                                activeThumbColor:
                                                                    AcadexApp
                                                                        .powderBlue,
                                                                onChanged: (value) {
                                                                  setDialogState(
                                                                    () {
                                                                      isGpa =
                                                                          value;
                                                                    },
                                                                  );
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                        ),

                                                        actions: [
                                                          TextButton(
                                                            onPressed: () {
                                                              Navigator.pop(
                                                                context,
                                                              );
                                                            },
                                                            child: const Text(
                                                              "Cancel",
                                                            ),
                                                          ),

                                                          ElevatedButton(
                                                            onPressed: () async {
                                                              final credits =
                                                                  double.tryParse(
                                                                    creditController
                                                                        .text,
                                                                  );

                                                              if (credits ==
                                                                  null)
                                                                return;

                                                              module.moduleCode =
                                                                  codeController
                                                                      .text;

                                                              module.moduleName =
                                                                  nameController
                                                                      .text;

                                                              module.credits =
                                                                  credits;

                                                              module.grade =
                                                                  grade;

                                                              module.isGpa =
                                                                  isGpa;

                                                              await module
                                                                  .save();

                                                              if (!mounted)
                                                                return;

                                                              Navigator.pop(
                                                                context,
                                                              );

                                                              setState(() {});
                                                            },
                                                            child: const Text(
                                                              "Save",
                                                            ),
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
                                              child: Text(
                                                "Edit",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: "delete",
                                              child: Text(
                                                "Delete",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
