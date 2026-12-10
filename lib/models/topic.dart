import 'subtopic.dart';

class Topic {
  final String id;
  final String title;
  final List<Subtopic> subtopics;
  DateTime? completedAt;

  Topic({
    required this.id,
    required this.title,
    List<Subtopic>? subtopics,
    this.completedAt,
  }) : subtopics = subtopics ?? [];

  bool get hasSubtopics => subtopics.isNotEmpty;

  /// A topic is done when it has a completedAt timestamp.
  /// For topics with subtopics, this is kept in sync by the provider.
  bool get isDone {
    if (hasSubtopics) {
      return subtopics.isNotEmpty && subtopics.every((s) => s.done);
    }
    return completedAt != null;
  }

  int get doneSubtopicsCount => subtopics.where((s) => s.done).length;
}
