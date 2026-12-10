import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../models/unit.dart';
import '../services/progress_store.dart';
import '../services/syllabus_loader.dart';

/// Bump this when bundled syllabus assets change in a release.
/// Progress is merged by stable IDs, so existing ticks are preserved.
const int kSyllabusVersion = 1;

class StudyProvider extends ChangeNotifier {
  final SyllabusLoader _loader;
  final ProgressStore _store;

  StudyProvider({SyllabusLoader? loader, ProgressStore? store})
      : _loader = loader ?? SyllabusLoader(),
        _store = store ?? ProgressStore();

  List<Subject> _subjects = [];
  bool _loading = true;
  String? _error;
  ThemeMode _themeMode = ThemeMode.system;

  List<Subject> get subjects => _subjects;
  bool get isLoading => _loading;
  String? get error => _error;
  ThemeMode get themeMode => _themeMode;

  // ---------- Aggregate stats ----------
  int get totalSubjects => _subjects.length;
  int get totalUnits => _subjects.fold(0, (s, sub) => s + sub.totalUnits);
  int get totalTopics => _subjects.fold(0, (s, sub) => s + sub.totalTopics);
  int get doneTopics => _subjects.fold(0, (s, sub) => s + sub.doneTopics);
  int get leftTopics => totalTopics - doneTopics;
  double get overallProgress => totalTopics == 0 ? 0 : doneTopics / totalTopics;
  int get overallPercent => (overallProgress * 100).round();

  Future<void> init() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await loadThemeMode();
      final loadedSubjects = await _loader.loadSubjects();
      final progress = await _store.load();

      // Merge saved progress into freshly loaded syllabus.
      _applyProgress(loadedSubjects, progress);
      _subjects = loadedSubjects;

      // Persist the current version marker (progress is already stored).
      await _store.saveVersion(kSyllabusVersion);

      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = 'Could not load syllabus.';
      notifyListeners();
    }
  }

  void _applyProgress(List<Subject> subjects, ProgressData progress) {
    for (final subject in subjects) {
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          if (topic.hasSubtopics) {
            for (final sub in topic.subtopics) {
              sub.done = progress.subtopicDone[sub.id] == true;
            }
            // Derive topic completion from subtopics.
            final allDone = topic.subtopics.every((s) => s.done);
            if (allDone) {
              final ts = progress.topicCompletedAt[topic.id];
              topic.completedAt = ts != null ? DateTime.fromMillisecondsSinceEpoch(ts) : null;
              // If no timestamp was saved but all subs are done, keep null (unknown time).
              // This preserves "ticks kept" without fabricating history.
            } else {
              topic.completedAt = null;
            }
          } else {
            final ts = progress.topicCompletedAt[topic.id];
            topic.completedAt = ts != null ? DateTime.fromMillisecondsSinceEpoch(ts) : null;
          }
        }
      }
    }
  }

  // ---------- Mutations ----------
  Future<void> toggleTopic(String subjectKey, String unitIdPrefix, String topicId) async {
    final topic = _findTopic(subjectKey, unitIdPrefix, topicId);
    if (topic == null) return;

    final nowDone = !topic.isDone;
    if (topic.hasSubtopics) {
      for (final sub in topic.subtopics) {
        sub.done = nowDone;
      }
      topic.completedAt = nowDone ? DateTime.now() : null;
    } else {
      topic.completedAt = nowDone ? DateTime.now() : null;
    }

    notifyListeners();
    await _persistProgress();
  }

  Future<void> toggleSubtopic(
    String subjectKey,
    String unitIdPrefix,
    String topicId,
    String subtopicId,
  ) async {
    final topic = _findTopic(subjectKey, unitIdPrefix, topicId);
    if (topic == null) return;
    final sub = topic.subtopics.where((s) => s.id == subtopicId).firstOrNull;
    if (sub == null) return;

    sub.done = !sub.done;
    final allDone = topic.subtopics.isNotEmpty && topic.subtopics.every((s) => s.done);
    if (allDone) {
      topic.completedAt ??= DateTime.now();
    } else {
      topic.completedAt = null;
    }

    notifyListeners();
    await _persistProgress();
  }

  Future<void> resetProgress() async {
    for (final subject in _subjects) {
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          topic.completedAt = null;
          for (final sub in topic.subtopics) {
            sub.done = false;
          }
        }
      }
    }
    notifyListeners();
    await _store.clearProgress();
    await _store.saveVersion(kSyllabusVersion);
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _saveThemeMode(mode);
  }

  Future<void> loadThemeMode() async {
    // Stored separately via SharedPreferences key.
    // Kept simple to avoid expanding ProgressStore API.
    final prefs = await _storeLoadPrefsTheme();
    if (prefs != null) {
      _themeMode = prefs;
      notifyListeners();
    }
  }

  Future<ThemeMode?> _storeLoadPrefsTheme() async {
    try {
      final store = await _ThemePref.load();
      return store;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveThemeMode(ThemeMode mode) async {
    try {
      await _ThemePref.save(mode);
    } catch (_) {
      // ignore
    }
  }

  Topic? _findTopic(String subjectKey, String unitIdPrefix, String topicId) {
    for (final subject in _subjects) {
      if (subject.key != subjectKey) continue;
      for (final unit in subject.units) {
        if (unit.idPrefix != unitIdPrefix) continue;
        for (final topic in unit.topics) {
          if (topic.id == topicId) return topic;
        }
      }
    }
    return null;
  }

  Future<void> _persistProgress() async {
    final topicCompletedAt = <String, int>{};
    final subtopicDone = <String, bool>{};
    for (final subject in _subjects) {
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          if (topic.completedAt != null) {
            topicCompletedAt[topic.id] = topic.completedAt!.millisecondsSinceEpoch;
          }
          for (final sub in topic.subtopics) {
            if (sub.done) {
              subtopicDone[sub.id] = true;
            }
          }
        }
      }
    }
    await _store.saveAll(
      ProgressData(topicCompletedAt: topicCompletedAt, subtopicDone: subtopicDone),
      version: kSyllabusVersion,
    );
  }

  // ---------- Dashboard helpers ----------
  List<DayCount> completedLast7Days() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return DayCount(date: d, count: 0);
    });
    final byKey = {for (final d in days) _dateKey(d.date): d};

    for (final subject in _subjects) {
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          if (topic.isDone && topic.completedAt != null) {
            final dt = topic.completedAt!.toLocal();
            final key = _dateKey(DateTime(dt.year, dt.month, dt.day));
            final bucket = byKey[key];
            if (bucket != null) bucket.count++;
          }
        }
      }
    }
    return days;
  }

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  List<NextUpItem> nextUpItems() {
    final items = <NextUpItem>[];
    for (final subject in _subjects) {
      Topic? foundTopic;
      Unit? foundUnit;
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          if (!topic.isDone) {
            foundTopic = topic;
            foundUnit = unit;
            break;
          }
        }
        if (foundTopic != null) break;
      }
      if (foundTopic != null && foundUnit != null) {
        items.add(NextUpItem(subject: subject, unit: foundUnit, topic: foundTopic));
      }
    }
    return items;
  }

  List<NextUpItem> pendingTopics({int limit = 20}) {
    final items = <NextUpItem>[];
    for (final subject in _subjects) {
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          if (!topic.isDone) {
            items.add(NextUpItem(subject: subject, unit: unit, topic: topic));
            if (items.length >= limit) return items;
          }
        }
      }
    }
    return items;
  }

  List<RecentCompletion> recentlyCompletedTopics({int limit = 10}) {
    final items = <RecentCompletion>[];
    for (final subject in _subjects) {
      for (final unit in subject.units) {
        for (final topic in unit.topics) {
          if (topic.isDone && topic.completedAt != null) {
            items.add(RecentCompletion(
              subject: subject,
              unit: unit,
              topic: topic,
              completedAt: topic.completedAt!,
            ));
          }
        }
      }
    }
    items.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    if (items.length > limit) return items.sublist(0, limit);
    return items;
  }
}

class DayCount {
  final DateTime date;
  int count;
  DayCount({required this.date, required this.count});
}

class NextUpItem {
  final Subject subject;
  final Unit unit;
  final Topic topic;
  NextUpItem({required this.subject, required this.unit, required this.topic});
}

class RecentCompletion {
  final Subject subject;
  final Unit unit;
  final Topic topic;
  final DateTime completedAt;
  RecentCompletion({
    required this.subject,
    required this.unit,
    required this.topic,
    required this.completedAt,
  });
}

/// Tiny helper to persist theme mode without bloating ProgressStore.
class _ThemePref {
  static const String _key = 'theme_mode';

  static Future<void> save(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  static Future<ThemeMode?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return null;
    }
  }
}
