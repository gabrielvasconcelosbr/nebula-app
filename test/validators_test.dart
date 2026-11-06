import 'package:flutter101/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidEmail', () {
    test('aceita e-mails comuns', () {
      expect(Validators.isValidEmail('ana@exemplo.com'), isTrue);
      expect(Validators.isValidEmail('  ana.silva@dominio.com.br  '), isTrue);
    });

    test('rejeita e-mails incompletos', () {
      expect(Validators.isValidEmail(''), isFalse);
      expect(Validators.isValidEmail('ana'), isFalse);
      expect(Validators.isValidEmail('ana@'), isFalse);
      expect(Validators.isValidEmail('ana@dominio'), isFalse);
      expect(Validators.isValidEmail('ana @dominio.com'), isFalse);
    });
  });

  group('passwordError', () {
    test('rejeita senha com menos de 8 caracteres', () {
      expect(Validators.passwordError('1234567'), isNotNull);
      expect(Validators.passwordError(''), isNotNull);
    });

    test('aceita senha com 8 caracteres ou mais', () {
      expect(Validators.passwordError('12345678'), isNull);
      expect(Validators.passwordError('uma senha bem longa'), isNull);
    });
  });

  group('isFullName', () {
    test('exige nome e sobrenome', () {
      expect(Validators.isFullName('Ana'), isFalse);
      expect(Validators.isFullName('   '), isFalse);
      expect(Validators.isFullName('Ana Silva'), isTrue);
      expect(Validators.isFullName('  Ana   Maria  Silva '), isTrue);
    });
  });
}