import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter101/services/analysis_failure.dart';
import 'package:flutter101/services/resume_text_extractor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('problema no PDF pede outro arquivo e mantém a mensagem do extrator', () {
    final failure = AnalysisFailure.from(
      const ResumeTextException('PDF com senha.'),
    );

    expect(failure.canRetry, isFalse);
    expect(failure.message, 'PDF com senha.');
  });

  test('demora demais permite tentar de novo', () {
    final failure = AnalysisFailure.from(TimeoutException('análise'));

    expect(failure.canRetry, isTrue);
    expect(failure.title, contains('demorou'));
  });

  test('cota esgotada pede para aguardar', () {
    final failure = AnalysisFailure.from(QuotaExceeded('quota'));

    expect(failure.message, contains('Aguarde'));
  });

  test('resposta inválida da IA', () {
    final failure = AnalysisFailure.from(const FormatException('json'));

    expect(failure.title, contains('inesperada'));
  });

  test('falha do App Check', () {
    final failure = AnalysisFailure.from(
      Exception('code: 403 body: App attestation failed.'),
    );

    expect(failure.title, contains('validar o app'));
  });

  test('sem internet', () {
    final failure = AnalysisFailure.from(
      Exception('SocketException: Failed host lookup'),
    );

    expect(failure.title, contains('Sem conexão'));
  });

  test('erro desconhecido usa a mensagem genérica', () {
    final failure = AnalysisFailure.from(Exception('algo estranho'));

    expect(failure.canRetry, isTrue);
    expect(failure.message, contains('sugestão geral'));
  });
}