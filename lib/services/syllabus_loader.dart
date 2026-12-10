import 'package:flutter/services.dart';
import '../models/subject.dart';
import '../models/subtopic.dart';
import '../models/topic.dart';
import '../models/unit.dart';

/// Parses syllabus text files and loads bundled syllabus assets.
class SyllabusParser {
  /// Parses a unit text file.
  ///
  /// [text] is the file content.
  /// [fallbackUnitName] is used when no UNIT heading is found (usually the file name).
  /// [subjectKey] and [unitNumberFallback] are used to build stable IDs.
  ParsedUnit parseUnitText(
    String text, {
    required String fallbackUnitName,
    required String subjectKey,
    int? unitNumberFallback,
  }) {
    final lines = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
    String? unitTitle;
    int? unitNumber;
    String? numberLabel;
    final topics = <ParsedTopic>[];
    ParsedTopic? currentTopic;
    var hasUnitHeading = false;

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      if (_isUnderline(line)) continue;
      if (_isIgnorableHeading(line)) continue;

      final unitMatch = _parseUnitHeading(line);
      if (unitMatch != null) {
        hasUnitHeading = true;
        unitNumber = unitMatch.number;
        numberLabel = unitMatch.label;
        unitTitle = unitMatch.title;
        currentTopic = null;
        continue;
      }

      final topicMatch = _parseTopicLine(line);
      if (topicMatch != null) {
        currentTopic = ParsedTopic(title: topicMatch, subtopics: []);
        topics.add(currentTopic);
        continue;
      }

      final subtopicMatch = _parseSubtopicLine(line);
      if (subtopicMatch != null && currentTopic != null) {
        currentTopic.subtopics.add(subtopicMatch);
        continue;
      }

      // Ignore any other line.
    }

    final resolvedNumber = unitNumber ?? unitNumberFallback ?? 1;
    final resolvedLabel = numberLabel ?? resolvedNumber.toString();
    final resolvedTitle = (hasUnitHeading && unitTitle != null && unitTitle.isNotEmpty)
        ? unitTitle
        : fallbackUnitName;

    return ParsedUnit(
      number: resolvedNumber,
      numberLabel: resolvedLabel,
      title: resolvedTitle,
      topics: topics,
      hadUnitHeading: hasUnitHeading,
    );
  }

  bool _isUnderline(String line) {
    return RegExp(r'^[\-=*_]{3,}$').hasMatch(line);
  }

  bool _isIgnorableHeading(String line) {
    final cleaned = _stripMarkdown(line).toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned == 'topic-wise list' || cleaned == 'topic wise list';
  }

  String _stripMarkdown(String line) {
    return line
        .replaceAll(RegExp(r'^[\s#*`_]+'), '')
        .replaceAll(RegExp(r'[\s#*`_]+$'), '')
        .trim();
  }

  _UnitHeading? _parseUnitHeading(String line) {
    final cleaned = _stripMarkdown(line);
    // Matches: UNIT-I: Name, UNIT 1 - Name, UNIT II: Name, UNIT-3. Name etc.
    final patterns = <RegExp>[
      RegExp(r'^UNIT\s*[-–—:.]*\s*([IVXLCDMivxlcdm]+|\d+)\s*[-–—:.]\s*(.+)$'),
      RegExp(r'^UNIT\s*[-–—:.]*\s*([IVXLCDMivxlcdm]+|\d+)\s+(.+)$'),
    ];
    for (final re in patterns) {
      final m = re.firstMatch(cleaned);
      if (m != null) {
        final rawNumber = m.group(1)!.trim();
        final title = m.group(2)!.trim();
        if (title.isEmpty) continue;
        return _UnitHeading(
          number: romanOrIntToInt(rawNumber),
          label: rawNumber.toUpperCase(),
          title: title,
        );
      }
    }
    return null;
  }

  String? _parseTopicLine(String line) {
    final m = RegExp(r'^\s*(\d+)\.\s+(.+)$').firstMatch(line);
    if (m == null) return null;
    final title = m.group(2)!.trim();
    return title.isEmpty ? null : title;
  }

  String? _parseSubtopicLine(String line) {
    final trimmed = line.trim();
    // Avoid markdown bold lines like **text**
    if (RegExp(r'^\*\*.+\*\*$').hasMatch(trimmed)) return null;
    final m = RegExp(r'^[*\-•]\s+(.+)$').firstMatch(trimmed);
    if (m == null) return null;
    final title = m.group(1)!.trim();
    return title.isEmpty ? null : title;
  }

  /// Converts Roman numerals (I, II, IV...) or decimal strings to int.
  static int romanOrIntToInt(String raw) {
    final s = raw.trim().toUpperCase();
    final asInt = int.tryParse(s);
    if (asInt != null) return asInt;
    const values = {'I': 1, 'V': 5, 'X': 10, 'L': 50, 'C': 100, 'D': 500, 'M': 1000};
    var total = 0;
    for (var i = 0; i < s.length; i++) {
      final cur = values[s[i]];
      if (cur == null) {
        // Unknown char; fall back to 0 so caller can handle.
        return 0;
      }
      final next = (i + 1 < s.length) ? (values[s[i + 1]] ?? 0) : 0;
      if (cur < next) {
        total -= cur;
      } else {
        total += cur;
      }
    }
    return total;
  }
}

class _UnitHeading {
  final int number;
  final String label;
  final String title;
  _UnitHeading({required this.number, required this.label, required this.title});
}

class ParsedUnit {
  final int number;
  final String numberLabel;
  final String title;
  final List<ParsedTopic> topics;
  final bool hadUnitHeading;

  ParsedUnit({
    required this.number,
    required this.numberLabel,
    required this.title,
    required this.topics,
    required this.hadUnitHeading,
  });
}

class ParsedTopic {
  final String title;
  final List<String> subtopics;
  ParsedTopic({required this.title, required this.subtopics});
}

/// Loads syllabus subjects from bundled assets.
class SyllabusLoader {
  final SyllabusParser _parser;
  SyllabusLoader({SyllabusParser? parser}) : _parser = parser ?? SyllabusParser();

  /// Loads all subjects from assets/syllabus/<subject_folder>/...
  Future<List<Subject>> loadSubjects() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final allAssets = manifest.listAssets();
    final syllabusAssets = allAssets
        .where((k) => k.startsWith('assets/syllabus/') && (k.endsWith('.txt') || k.endsWith('.md')))
        .toList()
      ..sort();

    // Group by subject folder.
    final Map<String, List<String>> bySubject = {};
    for (final asset in syllabusAssets) {
      final parts = asset.split('/');
      // assets/syllabus/<subject>/file.txt => 4 parts
      if (parts.length < 4) continue;
      final subjectFolder = parts[2];
      bySubject.putIfAbsent(subjectFolder, () => []).add(asset);
    }

    final subjectKeys = bySubject.keys.toList()
      ..sort((a, b) {
        final oa = _subjectOrder[a.toLowerCase()] ?? 999;
        final ob = _subjectOrder[b.toLowerCase()] ?? 999;
        if (oa != ob) return oa.compareTo(ob);
        return a.compareTo(b);
      });
    final subjects = <Subject>[];

    for (var i = 0; i < subjectKeys.length; i++) {
      final key = subjectKeys[i];
      final files = bySubject[key]!..sort(_compareAssetFiles);
      final units = <Unit>[];

      for (var fileIndex = 0; fileIndex < files.length; fileIndex++) {
        final assetPath = files[fileIndex];
        final text = await rootBundle.loadString(assetPath);
        final fileName = assetPath.split('/').last;
        final fallbackName = _fileNameToUnitName(fileName);
        final fallbackNumber = _extractNumberFromFileName(fileName) ?? (fileIndex + 1);

        final parsed = _parser.parseUnitText(
          text,
          fallbackUnitName: fallbackName,
          subjectKey: key,
          unitNumberFallback: fallbackNumber,
        );

        // Skip completely empty units (no topics parsed).
        if (parsed.topics.isEmpty) continue;

        final unitIdPrefix = '$key|${parsed.number}';
        final topics = <Topic>[];
        for (final pt in parsed.topics) {
          final topicId = '$unitIdPrefix|${pt.title.trim()}';
          final subtopics = <Subtopic>[];
          for (final st in pt.subtopics) {
            subtopics.add(Subtopic(
              id: '$topicId|${st.trim()}',
              title: st.trim(),
            ));
          }
          topics.add(Topic(
            id: topicId,
            title: pt.title.trim(),
            subtopics: subtopics,
          ));
        }

        units.add(Unit(
          idPrefix: unitIdPrefix,
          number: parsed.number == 0 ? fallbackNumber : parsed.number,
          numberLabel: parsed.numberLabel,
          title: parsed.title.trim(),
          topics: topics,
        ));
      }

      // Sort units by unit number, then by title.
      units.sort((a, b) {
        final cmp = a.number.compareTo(b.number);
        if (cmp != 0) return cmp;
        return a.title.compareTo(b.title);
      });

      subjects.add(Subject(
        key: key,
        name: folderNameToTitleCase(key),
        colorIndex: i,
        units: units,
      ));
    }

    return subjects;
  }

  static const Map<String, String> _subjectNameMap = {
    'toc': 'TOC Subject',
    'iwt': 'IWT Subject',
    'mis': 'MIS Subject',
    'ml': 'ML Subject',
  };

  static const Map<String, int> _subjectOrder = {
    'toc': 0,
    'iwt': 1,
    'mis': 2,
    'ml': 3,
  };

  static String folderNameToTitleCase(String folder) {
    final mapped = _subjectNameMap[folder.toLowerCase().trim()];
    if (mapped != null) return mapped;
    return folder
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join(' ');
  }

  static String _fileNameToUnitName(String fileName) {
    final base = fileName.replaceAll(RegExp(r'\.(txt|md)$', caseSensitive: false), '');
    final cleaned = base.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'Unit';
    // If it's like "unit 1" / "unit-1", make it "Unit 1"
    final m = RegExp(r'^unit\s*(\d+)$', caseSensitive: false).firstMatch(cleaned);
    if (m != null) return 'Unit ${m.group(1)}';
    return folderNameToTitleCase(cleaned.replaceAll(' ', '_'));
  }

  static int? _extractNumberFromFileName(String fileName) {
    final base = fileName.replaceAll(RegExp(r'\.(txt|md)$', caseSensitive: false), '');
    final m = RegExp(r'(\d+)').firstMatch(base);
    if (m == null) return null;
    return int.tryParse(m.group(1)!);
  }

  static int _compareAssetFiles(String a, String b) {
    final na = _extractNumberFromFileName(a.split('/').last);
    final nb = _extractNumberFromFileName(b.split('/').last);
    if (na != null && nb != null && na != nb) return na.compareTo(nb);
    return a.compareTo(b);
  }
}
