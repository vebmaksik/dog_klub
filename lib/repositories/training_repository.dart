import '../models/lesson.dart';
import '../models/training_group.dart';
import '../models/venue.dart';

abstract interface class TrainingRepository {
  Future<List<TrainingGroup>> groups();
  Future<List<Lesson>> lessons({int? groupId});
  Future<List<Venue>> venues();
}
