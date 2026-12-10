import 'topic.dart';

class Unit {
  final String idPrefix; // subjectKey|unitNumber
  final int number;
  final String numberLabel; // original label like "I" or "1"
  final String title;
  final List<Topic> topics;

  Unit({
    required this.idPrefix,
    required this.number,
    required this.numberLabel,
    required this.title,
    List<Topic>? topics,
  }) : topics = topics ?? [];

  int get totalTopics => topics.length;
  int get doneTopics => topics.where((t) => t.isDone).length;
  int get leftTopics => totalTopics - doneTopics;
  double get progress => totalTopics == 0 ? 0 : doneTopics / totalTopics;
  int get progressPercent => (progress * 100).round();
}
