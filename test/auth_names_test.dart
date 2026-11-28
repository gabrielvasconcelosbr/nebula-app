import 'package:flutter101/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nome completo', () {
    test('mantém nome e sobrenome', () {
      expect(AuthService.fullNameFrom('Gabriel Vasconcelos', 'a@b.com'), 'Gabriel Vasconcelos');
    });

    test('mantém todos os sobrenomes', () {
      expect(AuthService.fullNameFrom('Maria da Silva Souza', null), 'Maria da Silva Souza');
    });

    test('tira espaços sobrando', () {
      expect(AuthService.fullNameFrom('  Gabriel   Vasconcelos  ', null), 'Gabriel Vasconcelos');
    });

    test('sem nome usa o começo do e-mail', () {
      expect(AuthService.fullNameFrom(null, 'gabriel.v@exemplo.com'), 'gabriel.v');
    });

    test('nome vazio ou só espaços também usa o e-mail', () {
      expect(AuthService.fullNameFrom('', 'ana@exemplo.com'), 'ana');
      expect(AuthService.fullNameFrom('   ', 'ana@exemplo.com'), 'ana');
    });

    test('sem nome e sem e-mail vira Estudante', () {
      expect(AuthService.fullNameFrom(null, null), 'Estudante');
      expect(AuthService.fullNameFrom('', ''), 'Estudante');
    });

    test('e-mail sem arroba não serve de nome', () {
      expect(AuthService.fullNameFrom(null, 'sem-arroba'), 'Estudante');
    });
  });

  group('primeiro nome', () {
    test('é a primeira palavra do nome', () {
      expect(AuthService.firstNameFrom('Gabriel Vasconcelos', null), 'Gabriel');
      expect(AuthService.firstNameFrom('  Maria da Silva ', null), 'Maria');
    });

    test('nome único continua igual', () {
      expect(AuthService.firstNameFrom('Gabriel', null), 'Gabriel');
    });

    test('sem nome usa o e-mail e, sem nada, Estudante', () {
      expect(AuthService.firstNameFrom(null, 'ana@exemplo.com'), 'ana');
      expect(AuthService.firstNameFrom(null, null), 'Estudante');
    });

    test('o primeiro nome é sempre o começo do nome completo', () {
      const samples = [
        ['Gabriel Vasconcelos', 'a@b.com'],
        ['Maria da Silva Souza', null],
        ['  João   Pedro ', null],
        [null, 'ana@exemplo.com'],
        [null, null],
      ];

      for (final sample in samples) {
        final full = AuthService.fullNameFrom(sample[0], sample[1]);
        final first = AuthService.firstNameFrom(sample[0], sample[1]);

        expect(full.startsWith(first), isTrue, reason: '$sample');
      }
    });
  });
}