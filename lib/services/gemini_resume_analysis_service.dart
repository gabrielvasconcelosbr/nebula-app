import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import '../models/picked_resume.dart';
import 'auth_service.dart';
import 'resume_ai_config.dart';
import 'resume_ai_parser.dart';
import 'resume_analysis_service.dart';
import 'resume_anonymizer.dart';
import 'resume_text_extractor.dart';

/// Análise real: extrai e anonimiza no celular, pede a análise ao Gemini
/// e confere a resposta antes de entregar o perfil às telas.
class GeminiResumeAnalysisService implements ResumeAnalysisService {
  const GeminiResumeAnalysisService();

  @override
  Stream<AnalysisUpdate> analyze(PickedResume file) async* {
    final path = file.path;
    if (path == null) {
      throw const ResumeTextException(
        'Não foi possível acessar o arquivo selecionado.',
      );
    }

    // Etapa 1: preparar o arquivo (tudo no celular)
    yield const AnalysisUpdate(stepIndex: 0, progress: 0.05);

    final text = await const ResumeTextExtractor().extract(path);
    final name = AuthService.displayName?.trim();
    final anonymized = const ResumeAnonymizer().anonymize(
      text,
      knownNames: [if (name != null && name.isNotEmpty) name],
    );

    // Etapa 2: o Gemini lê experiências e competências
    yield const AnalysisUpdate(stepIndex: 1, progress: 0.25);

    final model = FirebaseAI.googleAI().generativeModel(
      model: ResumeAiConfig.model,
      systemInstruction: ResumeAiConfig.systemInstruction,
      generationConfig: ResumeAiConfig.generationConfig,
    );
    final request = model.generateContent([
      Content.text(ResumeAiConfig.userPrompt(anonymized)),
    ]);

    // Enquanto o Gemini responde, a barra avança devagar até 78%,
    // para a tela não parecer travada.
    var finished = false;
    request.whenComplete(() => finished = true).ignore();

    var progress = 0.25;
    while (!finished) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!finished && progress < 0.78) {
        progress += 0.02;
        yield AnalysisUpdate(stepIndex: 1, progress: progress);
      }
    }

    final response = await request;
    if (kDebugMode) debugPrint('🤖 RESPOSTA DO GEMINI: ${response.text}');

    // Etapa 3: conferir a resposta e calcular o nível
    yield const AnalysisUpdate(stepIndex: 2, progress: 0.85);

    final profile = const ResumeAiParser().parse(response.text);

    yield AnalysisUpdate(stepIndex: 2, progress: 1, result: profile);
  }
}