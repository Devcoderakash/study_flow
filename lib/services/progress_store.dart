import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists only user progress (not syllabus content).
class ProgressStore {
  static const String _topicKey = 'topic_completed_at'; // topicId -> millis
  static const String _subtopicKey = 'subtopic_done'; // subtopicId -> bool
  static const String _versionKey = 'syllabus_version';

  Future<ProgressData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final topicMap = _decodeTopicMap(prefs.getString(_topicKey));
    final subtopicMap = _decodeSubtopicMap(prefs.getString(_subtopicKey));
    final version = prefs.getInt(_versionKey);
    return ProgressData(
      topicCompletedAt: topicMap,
      subtopicDone: subtopicMap,
      savedVersion: version,
    );
  }

  Future<void> saveTopicCompletedAt(Map<String, int> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_topicKey, jsonEncode(map));
  }

  Future<void> saveSubtopicDone(Map<String, bool> map) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_subtopicKey, jsonEncode(map));
  }

  Future<void> saveVersion(int version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_versionKey, version);
  }

  Future<void> saveAll(ProgressData data, {int? version}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_topicKey, jsonEncode(data.topicCompletedAt));
    await prefs.setString(_subtopicKey, jsonEncode(data.subtopicDone));
    if (version != null) {
      await prefs.setInt(_versionKey, version);
    }
  }

  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_topicKey);
    await prefs.remove(_subtopicKey);
    // Keep version key; syllabus is rebuilt from assets anyway.
  }

  Map<String, int> _decodeTopicMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final result = <String, int>{};
      decoded.forEach((key, value) {
        if (key is String && value is int) {
          result[key] = value;
        } else if (key is String && value is num) {
          result[key] = value.toInt();
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Map<String, bool> _decodeSubtopicMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final result = <String, bool>{};
      decoded.forEach((key, value) {
        if (key is String && value is bool) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }
}

class ProgressData {
  final Map<String, int> topicCompletedAt; // topicId -> epoch millis
  final Map<String, bool> subtopicDone; // subtopicId -> done
  final int? savedVersion;

  ProgressData({
    required this.topicCompletedAt,
    required this.subtopicDone,
    this.savedVersion,
  });
}
