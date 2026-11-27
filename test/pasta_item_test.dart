import 'package:flutter_test/flutter_test.dart';

import 'package:copypasta/models/pasta_item.dart';

void main() {
  group('ChecklistEntry', () {
    test('parses ticked, unticked and plain lines', () {
      final entries = ChecklistEntry.parse('- [x] Milk\n- [ ] Eggs\n\nBread\n* [X] Tea');
      expect(entries.map((e) => e.text), ['Milk', 'Eggs', 'Bread', 'Tea']);
      expect(entries.map((e) => e.done), [true, false, false, true]);
    });

    test('serializes to task lines and drops empty rows', () {
      final body = ChecklistEntry.serialize([
        const ChecklistEntry('Milk', done: true),
        const ChecklistEntry('  '),
        const ChecklistEntry(' Eggs '),
      ]);
      expect(body, '- [x] Milk\n- [ ] Eggs');
    });

    test('round-trips through parse', () {
      const body = '- [x] One\n- [ ] Two';
      expect(ChecklistEntry.serialize(ChecklistEntry.parse(body)), body);
    });
  });

  group('PastaItem kinds', () {
    Map<String, dynamic> json(String kind, String body) => {
          'id': 'a1',
          'kind': kind,
          'title': 'T',
          'body': body,
          'createdAt': '2026-01-01T00:00:00Z',
        };

    test('reads checklist and snippet kinds', () {
      final list = PastaItem.fromJson(json('checklist', '- [ ] A'))!;
      expect(list.kind, PastaKind.checklist);
      expect(list.kindLabel, 'Checklist');
      expect(list.checklist.single.text, 'A');

      final snippet = PastaItem.fromJson(json('snippet', 'ls -la'))!;
      expect(snippet.kind, PastaKind.snippet);
      expect(snippet.checklist, isEmpty);
      expect(snippet.copyPayload, 'ls -la');
    });

    test('unknown kinds fall back to note', () {
      expect(PastaItem.fromJson(json('poem', 'x'))!.kind, PastaKind.note);
    });

    test('kind survives a JSON round trip', () {
      final item = PastaItem.fromJson(json('checklist', '- [x] A'))!;
      expect(PastaItem.fromJson(item.toJson())!.kind, PastaKind.checklist);
    });
  });
}
