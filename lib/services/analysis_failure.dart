import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

import 'resume_text_extractor.dart';

/// O que mostrar ao usuário quando a análise do currículo falha.
class AnalysisFailure {
  final String title;
  final String message;

  /// true: vale tentar de novo com o mesmo arquivo.
  /// false: o problema está no arquivo, então é preciso escolher outro.
  final bool canRetry;

  const AnalysisFailure({
    required this.title,
    required this.message,
    this.canRetry = true,
  });

  factory AnalysisFailure.from(Object error) {
    // Problemas no PDF: as mensagens já foram escritas no extrator.
    if (error is ResumeTextException) {
      return AnalysisFailure(
        title: 'Não conseguimos\nler seu currículo',
        message: error.message,
        canRetry: false,
      );
    }

    if (error is TimeoutException) {
      return const AnalysisFailure(
        title: 'A análise demorou\nmais que o normal',
        message: 'Confira sua conexão com a internet e tente de novo.',
      );
    }

    if (error is QuotaExceeded) {
      return const AnalysisFailure(
        title: 'Muitas análises\nao mesmo tempo',
        message: 'Atingimos o limite de análises por agora. '
            'Aguarde um minuto e tente de novo.',
      );
    }

    if (error is FormatException) {
      return const AnalysisFailure(
        title: 'Recebemos uma\nresposta inesperada',
        message: 'A análise voltou num formato diferente do esperado. Tente de novo.',
      );
    }

    final text = error.toString();

    final isAppCheck =
        (error is FirebaseException && error.plugin == 'firebase_app_check') ||
            text.contains('App attestation') ||
            text.contains('App Check');
    if (isAppCheck) {
      return const AnalysisFailure(
        title: 'Não conseguimos\nvalidar o app',
        message: 'Houve um problema de segurança ao falar com o servidor. '
            'Tente de novo em instantes.',
      );
    }

    final isOffline = text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('ClientException');
    if (isOffline) {
      return const AnalysisFailure(
        title: 'Sem conexão\ncom a internet',
        message: 'A análise precisa de internet. Confira sua conexão e tente de novo.',
      );
    }

    return const AnalysisFailure(
      title: 'Não conseguimos\nler seu currículo',
      message: 'Tente de novo ou continue com uma sugestão geral de trilha.',
    );
  }
}