enum AttendanceStatus { present, absent, late }

class Attendance {
  final int id;
  final int lessonId;
  final int dogId;
  final AttendanceStatus status;
  const Attendance({
    required this.id,
    required this.lessonId,
    required this.dogId,
    required this.status,
  });
}
