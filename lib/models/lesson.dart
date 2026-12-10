class Lesson {
  final int id;
  final int groupId;
  final DateTime scheduledAt;
  final String topic;
  final int durationMinutes;
  const Lesson({
    required this.id,
    required this.groupId,
    required this.scheduledAt,
    required this.topic,
    required this.durationMinutes,
  });
}
