import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import '../assignment/assignment.dart';
import '../assignment/assignment_model.dart';
import '../attendance/attendance_page.dart';
import '../attendance/lecture_model.dart';
import '../exam/exam.dart';
import '../exam/exam_model.dart';
import '../gpa/gpa.dart';
import '../gpa/gpa_module_model.dart';
import '../gpa/grade_points.dart';
import '../gpa/semester_model.dart';
import '../profile/profile_model.dart';
import '../timetable/timetable.dart';
import '../timetable/timetable_model.dart';
import '../widgets/page_background.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _midnightNavy = Color(0xFF001744);
  static const _powderBlue = Color(0xFFC2DEFE);
  static const _greetingBlue = Color(0xFF2E67A3);
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final profileBox = Hive.box<Profile>('profile');
    final semesterBox = Hive.box<Semester>('semesters');
    final gpaModuleBox = Hive.box<GpaModule>('gpaModules');
    final lectureBox = Hive.box<Lecture>('lectures');
    final timetableModuleBox = Hive.box<TimetableModule>('timetableModules');
    final timetableSlotBox = Hive.box<TimetableSlot>('timetableSlots');
    final assignmentBox = Hive.box<Assignment>('assignments');
    final examBox = Hive.box<Exam>('exams');

    return AnimatedBuilder(
      animation: Listenable.merge([
        profileBox.listenable(),
        semesterBox.listenable(),
        gpaModuleBox.listenable(),
        lectureBox.listenable(),
        timetableModuleBox.listenable(),
        timetableSlotBox.listenable(),
        assignmentBox.listenable(),
        examBox.listenable(),
      ]),
      builder: (context, _) {
        final profile = profileBox.getAt(0);
        final overallGpa = _calculateOverallGpa(semesterBox, gpaModuleBox);
        final attendance = _calculateAttendance(lectureBox);
        final nextClass = _nextClassLabel(
          context,
          timetableModuleBox,
          timetableSlotBox,
        );
        final nextAssignment = _nextAssignmentLabel(assignmentBox);
        final nextExam = _nextExamLabel(examBox);

        return Scaffold(
          backgroundColor: Colors.white,
          body: PageBackground(
            child: SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final horizontalPadding = constraints.maxWidth < 360
                      ? 16.0
                      : 22.0;
                  final verticalPadding = constraints.maxHeight < 640
                      ? 18.0
                      : 26.0;
                  final contentHeight =
                      constraints.maxHeight > verticalPadding * 2
                      ? constraints.maxHeight - verticalPadding * 2
                      : 0.0;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(vertical: verticalPadding),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: contentHeight),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _header(profile?.name ?? 'User'),
                                const SizedBox(height: 24),
                                _gpaCard(
                                  context,
                                  overallGpa.toStringAsFixed(2),
                                ),
                                const SizedBox(height: 14),
                                _timetableCard(context, nextClass),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _metricCard(
                                        icon: Icons.fact_check_outlined,
                                        value:
                                            '${attendance.toStringAsFixed(1)}%',
                                        label: 'Attendance',
                                        onTap: () => _openPage(
                                          context,
                                          const AttendancePage(),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _metricCard(
                                        icon: Icons.task_alt,
                                        value: assignmentBox.length.toString(),
                                        label: 'Assignments',
                                        onTap: () => _openPage(
                                          context,
                                          const AssignmentPage(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Coming up',
                                  style: GoogleFonts.poppins(
                                    color: _midnightNavy,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _comingUpCard(
                                  context,
                                  nextAssignment,
                                  nextExam,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good Morning,',
          style: GoogleFonts.poppins(
            color: _greetingBlue,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: _midnightNavy,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _gpaCard(BuildContext context, String gpa) {
    return _wideCard(
      onTap: () => _openPage(context, const GpaPage()),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Overall GPA :',
                  style: GoogleFonts.poppins(
                    color: _midnightNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gpa,
                  style: GoogleFonts.poppins(
                    color: _midnightNavy,
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.school_rounded, color: _midnightNavy, size: 44),
        ],
      ),
    );
  }

  Widget _timetableCard(BuildContext context, String nextClass) {
    return _wideCard(
      onTap: () => _openPage(context, const TimetablePage()),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time table :',
                  style: GoogleFonts.poppins(
                    color: _midnightNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Next :',
                  style: GoogleFonts.poppins(
                    color: _midnightNavy,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  nextClass,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: _midnightNavy,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.calendar_month_rounded,
            color: _midnightNavy,
            size: 36,
          ),
        ],
      ),
    );
  }

  Widget _metricCard({
    required IconData icon,
    required String value,
    required String label,
    required VoidCallback? onTap,
  }) {
    return _wideCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _midnightNavy, size: 26),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: _midnightNavy,
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              color: _midnightNavy,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _comingUpCard(
    BuildContext context,
    String nextAssignment,
    String nextExam,
  ) {
    return _wideCard(
      child: Column(
        children: [
          _comingUpRow(
            icon: Icons.assignment_outlined,
            title: 'Assignments',
            detail: nextAssignment,
            onTap: () => _openPage(context, const AssignmentPage()),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0x40001744)),
          ),
          _comingUpRow(
            icon: Icons.event_note_outlined,
            title: 'Exams',
            detail: nextExam,
            onTap: () => _openPage(context, const ExamPage()),
          ),
        ],
      ),
    );
  }

  Widget _comingUpRow({
    required IconData icon,
    required String title,
    required String detail,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, color: _midnightNavy, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: _midnightNavy,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: _midnightNavy,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _nextAssignmentLabel(Box<Assignment> box) {
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final upcoming =
        box.values.where((assignment) {
          final date = assignment.date;
          return !DateTime(
            date.year,
            date.month,
            date.day,
          ).isBefore(startOfToday);
        }).toList()..sort((a, b) {
          final aDate = a.startTime ?? a.deadline ?? a.date;
          final bDate = b.startTime ?? b.deadline ?? b.date;
          return aDate.compareTo(bDate);
        });

    if (upcoming.isEmpty) return 'No upcoming assignments';

    final next = upcoming.first;
    final date = next.startTime ?? next.deadline ?? next.date;
    return '${next.title} · ${_shortDate(date)}';
  }

  String _nextExamLabel(Box<Exam> box) {
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final upcoming =
        box.values.where((exam) {
          final date = exam.date;
          return date != null &&
              !DateTime(date.year, date.month, date.day).isBefore(startOfToday);
        }).toList()..sort((a, b) {
          final aDate = a.startTime ?? a.date!;
          final bDate = b.startTime ?? b.date!;
          return aDate.compareTo(bDate);
        });

    if (upcoming.isEmpty) return 'No upcoming exams';

    final next = upcoming.first;
    return '${next.module} · ${_shortDate(next.date!)}';
  }

  String _shortDate(DateTime date) => '${date.day}/${date.month}';

  Widget _wideCard({
    required Widget child,
    VoidCallback? onTap,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  }) {
    return Material(
      color: _powderBlue.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(padding: padding, child: child),
      ),
    );
  }

  double _calculateOverallGpa(
    Box<Semester> semesterBox,
    Box<GpaModule> moduleBox,
  ) {
    var weightedGradePoints = 0.0;
    var weightedCredits = 0.0;

    for (var index = 0; index < semesterBox.length; index++) {
      final semester = semesterBox.getAt(index)!;
      final semesterKey = semesterBox.keyAt(index);
      final modules = moduleBox.values.where(
        (module) => module.semesterKey == semesterKey && module.isGpa,
      );

      for (final module in modules) {
        weightedGradePoints +=
            semester.weight * module.credits * gradePoints[module.grade]!;
        weightedCredits += semester.weight * module.credits;
      }
    }

    return weightedCredits == 0 ? 0 : weightedGradePoints / weightedCredits;
  }

  double _calculateAttendance(Box<Lecture> lectureBox) {
    var totalHours = 0.0;
    var presentHours = 0.0;

    for (final lecture in lectureBox.values) {
      totalHours += lecture.durationHours;
      if (lecture.attended) {
        presentHours += lecture.durationHours;
      }
    }

    return totalHours == 0 ? 0 : presentHours / totalHours * 100;
  }

  String _nextClassLabel(
    BuildContext context,
    Box<TimetableModule> moduleBox,
    Box<TimetableSlot> slotBox,
  ) {
    final modules = moduleBox.values.toList();
    if (modules.isEmpty || slotBox.isEmpty) return 'No upcoming classes';

    var latestSemester = modules.first.semesterNo;
    for (final module in modules.skip(1)) {
      if (module.semesterNo > latestSemester) {
        latestSemester = module.semesterNo;
      }
    }

    final now = DateTime.now();
    TimetableModule? nextModule;
    DateTime? nextStart;

    for (final slot in slotBox.values) {
      final module = moduleBox.get(slot.moduleKey);
      final weekday = _weekdays.indexOf(slot.day);
      if (module == null ||
          module.semesterNo != latestSemester ||
          weekday < 0) {
        continue;
      }

      final daysUntil = (weekday - (now.weekday - 1) + 7) % 7;
      var occurrence = DateTime(
        now.year,
        now.month,
        now.day + daysUntil,
        slot.startTime.hour,
        slot.startTime.minute,
      );
      if (!occurrence.isAfter(now)) {
        occurrence = occurrence.add(const Duration(days: 7));
      }

      if (nextStart == null || occurrence.isBefore(nextStart)) {
        nextModule = module;
        nextStart = occurrence;
      }
    }

    if (nextModule == null || nextStart == null) {
      return 'No upcoming classes';
    }

    final time = TimeOfDay.fromDateTime(nextStart).format(context);
    return '${nextModule.code} · ${_weekdays[nextStart.weekday - 1]} at $time';
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}
