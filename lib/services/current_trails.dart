import '../models/trail.dart';

List<Trail> currentTrails(
  Iterable<Trail> all, {
  required bool Function(Trail trail) isActive,
  required int Function(String trailId) lastActivity,
}) {
  final active = all.where(isActive).toList();
  final order = {for (int i = 0; i < active.length; i++) active[i].id: i};

  active.sort((a, b) {
    final byActivity = lastActivity(b.id).compareTo(lastActivity(a.id));

    if (byActivity != 0) return byActivity;

    return order[a.id]!.compareTo(order[b.id]!);
  });

  return active;
}

Lesson? nextLesson(Trail trail, bool Function(String lessonId) isDone) {
  for (final lesson in trail.lessons) {
    if (!isDone(lesson.id)) return lesson;
  }

  return null;
}
