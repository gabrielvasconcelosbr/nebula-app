import 'package:flutter101/models/note.dart';
import 'package:flutter_test/flutter_test.dart';

Note _note(String text) {
  final date = DateTime(2026, 11, 5, 14, 7);

  return Note(id: '1', text: text, createdAt: date, updatedAt: date);
}

void main() {
  group('Note', () {
    test('o titulo e a primeira linha e a previa e o resto', () {
      final note = _note('Revisar Flutter\nWidgets e estado\nlistas');

      expect(note.title, 'Revisar Flutter');
      expect(note.preview, 'Widgets e estado listas');
    });

    test('sem texto usa um titulo padrao e previa vazia', () {
      final note = _note('   ');

      expect(note.title, 'Sem título');
      expect(note.preview, '');
    });

    test('formata a data de edicao', () {
      expect(_note('a').updatedLabel, '05/11 · 14:07');
    });

    test('copyWith troca so o que foi pedido', () {
      final original = _note('antes');
      final later = DateTime(2026, 11, 6, 9, 30);
      final changed = original.copyWith(text: 'depois', updatedAt: later);

      expect(changed.id, original.id);
      expect(changed.text, 'depois');
      expect(changed.createdAt, original.createdAt);
      expect(changed.updatedAt, later);
    });

    test('ida e volta em JSON preserva os dados', () {
      final original = _note('texto\ncom duas linhas');
      final restored = Note.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.text, original.text);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
    });
  });
}