import 'package:hive_ce_flutter/hive_flutter.dart';

import '../assignment/assignment_model.dart';
import '../attendance/attendance_module_model.dart';
import '../profile/profile_model.dart';
import '../attendance/lecture_model.dart';
import '../exam/exam_model.dart';
import '../gpa/semester_model.dart';
import '../gpa/gpa_module_model.dart';
import '../timetable/timetable_model.dart';

class DatabaseService {
  static Future<void> initialize() async {
    await Hive.initFlutter();

    Hive.registerAdapter(ProfileAdapter());
    Hive.registerAdapter(AssignmentAdapter());
    Hive.registerAdapter(AttendanceModuleAdapter());
    Hive.registerAdapter(LectureAdapter());
    Hive.registerAdapter(SemesterAdapter());
    Hive.registerAdapter(GpaModuleAdapter());
    Hive.registerAdapter(TimetableModuleAdapter());
    Hive.registerAdapter(TimetableSlotAdapter());
    Hive.registerAdapter(ExamAdapter());

    await Hive.openBox<Profile>('profile');
    await Hive.openBox<Assignment>('assignments');
    await Hive.openBox<AttendanceModule>('attendance');
    await Hive.openBox<Lecture>('lectures');
    await Hive.openBox<Semester>('semesters');
    await Hive.openBox<GpaModule>('gpaModules');
    await Hive.openBox<TimetableModule>('timetableModules');
    await Hive.openBox<TimetableSlot>('timetableSlots');
    await Hive.openBox<Exam>('exams');
    await Hive.openBox<String>('quickNotes');
  }
}
