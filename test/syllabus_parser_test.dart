import 'package:flutter_test/flutter_test.dart';
import 'package:study_tracker/services/syllabus_loader.dart';

void main() {
  group('SyllabusParser', () {
    final parser = SyllabusParser();

    test('parses UNIT heading, topics, and subtopics', () {
      const text = '''
UNIT-I: Introduction to Web
---------------------------
Topic-wise List

1. Web fundamentals and how the web works
2. Client-server architecture
* Request/response cycle
* Roles of client and server
3. HTTP protocol and request methods
''';
      final unit = parser.parseUnitText(
        text,
        fallbackUnitName: 'Unit 1',
        subjectKey: 'web_technology',
      );

      expect(unit.number, 1);
      expect(unit.numberLabel.toUpperCase(), 'I');
      expect(unit.title, 'Introduction to Web');
      expect(unit.hadUnitHeading, true);
      expect(unit.topics.length, 3);
      expect(unit.topics[0].title, 'Web fundamentals and how the web works');
      expect(unit.topics[1].subtopics, ['Request/response cycle', 'Roles of client and server']);
      expect(unit.topics[2].subtopics, isEmpty);
    });

    test('uses file name as unit name when no UNIT heading exists', () {
      const text = '''
1. Arrays and linked lists
2. Stacks and queues
- LIFO concept
- FIFO concept
''';
      final unit = parser.parseUnitText(
        text,
        fallbackUnitName: 'Unit 2',
        subjectKey: 'data_structures',
        unitNumberFallback: 2,
      );

      expect(unit.hadUnitHeading, false);
      expect(unit.title, 'Unit 2');
      expect(unit.number, 2);
      expect(unit.topics.length, 2);
      expect(unit.topics[1].subtopics.length, 2);
    });

    test('handles markdown symbols, roman/digit units, and ignores junk lines', () {
      const text = '''
# **UNIT 2 - HTML & CSS**
======
1. HTML document structure
**some random note**
2. CSS selectors
- Class selectors
''';
      final unit = parser.parseUnitText(
        text,
        fallbackUnitName: 'Fallback',
        subjectKey: 'web_technology',
      );

      expect(unit.number, 2);
      expect(unit.title, 'HTML & CSS');
      expect(unit.topics.map((t) => t.title), ['HTML document structure', 'CSS selectors']);
      expect(unit.topics[1].subtopics, ['Class selectors']);
    });

    test('romanOrIntToInt converts values', () {
      expect(SyllabusParser.romanOrIntToInt('I'), 1);
      expect(SyllabusParser.romanOrIntToInt('IV'), 4);
      expect(SyllabusParser.romanOrIntToInt('VII'), 7);
      expect(SyllabusParser.romanOrIntToInt('12'), 12);
    });
  });
}
