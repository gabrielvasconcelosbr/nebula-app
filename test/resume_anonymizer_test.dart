import 'package:flutter101/services/resume_anonymizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const anonymizer = ResumeAnonymizer();

  group('contatos', () {
    test('remove e-mail', () {
      expect(
        anonymizer.anonymize('Contato: ana.silva+cv@gmail.com'),
        'Contato: [EMAIL]',
      );
    });

    test('remove telefones em vários formatos', () {
      expect(anonymizer.anonymize('(81) 99876-5432'), '[TELEFONE]');
      expect(anonymizer.anonymize('+55 81 9 8765-4321'), '[TELEFONE]');
      expect(anonymizer.anonymize('8133224455'), '[TELEFONE]');
    });

    test('remove links pessoais', () {
      expect(anonymizer.anonymize('linkedin.com/in/ana-silva'), '[LINK]');
      expect(anonymizer.anonymize('https://github.com/anas'), '[LINK]');
    });
  });

  group('documentos e dados pessoais', () {
    test('remove CPF e CEP', () {
      expect(anonymizer.anonymize('CPF: 123.456.789-09'), 'CPF: [CPF]');
      expect(anonymizer.anonymize('CEP 51020-000'), 'CEP [CEP]');
    });

    test('remove a linha inteira do endereço', () {
      expect(
        anonymizer.anonymize('Rua das Flores, 123 - Recife'),
        '[ENDEREÇO]',
      );
    });

    test('remove data de nascimento e idade', () {
      expect(
        anonymizer.anonymize('Data de nascimento: 01/02/1999'),
        '[DADO PESSOAL]',
      );
      expect(anonymizer.anonymize('Idade: 27 anos'), '[DADO PESSOAL]');
    });
  });

  group('nome', () {
    test('remove o nome conhecido no cabeçalho', () {
      expect(
        anonymizer.anonymize(
          'Ângela Maria da Silva\nDesenvolvedora Mobile',
          knownNames: ['Ângela Maria da Silva'],
        ),
        '[NOME]\nDesenvolvedora Mobile',
      );
    });

    test('remove partes do nome no meio do texto', () {
      expect(
        anonymizer.anonymize(
          'Analista\nA Ângela liderou o time.',
          knownNames: ['Ângela Maria da Silva'],
        ),
        'Analista\nA [NOME] liderou o time.',
      );
    });

    test('detecta o nome no topo mesmo sem nome conhecido', () {
      expect(
        anonymizer.anonymize('Currículo\nJoão Pedro Santos\nDesenvolvedor'),
        'Currículo\n[NOME]\nDesenvolvedor',
      );
    });
  });

  test('preserva as informações profissionais', () {
    const text = 'Analista - Empresa X (2019-2021)\n'
        'Jan 2019 - Dez 2021\n'
        'Versão 2.10.5\n'
        'Habilidades: Flutter, Dart, SQL';

    expect(anonymizer.anonymize(text), text);
  });
}