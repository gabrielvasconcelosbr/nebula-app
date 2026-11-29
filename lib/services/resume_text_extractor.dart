import 'package:pdfrx/pdfrx.dart';

/// aqui vai ficar uma mensagem amigável quando não dá para ler o currículo.
class ResumeTextException implements Exception {
  final String message;

  const ResumeTextException(this.message);

  @override
  String toString() => message;
}

/// aqui extraimos o texto de um currículo em PDF, direto no celular.
class ResumeTextExtractor {
  const ResumeTextExtractor();

  /// colocando um minimo de caracteres para considerar que o PDF tem texto de verdade.
  static const int minCharacters = 200;

  Future<String> extract(String path) async {
    final PdfDocument document;

    try {
      document = await PdfDocument.openFile(path);
    } on PdfPasswordException {
      throw const ResumeTextException(
        'Este PDF está protegido por senha. Envie uma versão sem senha.',
      );
    } catch (_) {
      throw const ResumeTextException(
        'Não foi possível abrir o PDF. Verifique se o arquivo não está corrompido.',
      );
    }

    try {
      final buffer = StringBuffer();

      for (final page in document.pages) {
        final pageText = await page.loadStructuredText(ensureLoaded: true);
        buffer.writeln(pageText.fullText);
      }

      final text = buffer.toString().trim();
      final visibleChars = text.replaceAll(RegExp(r'\s'), '').length;

      if (visibleChars < minCharacters) {
        throw const ResumeTextException(
          'Não encontramos texto neste PDF. Ele parece ser uma imagem escaneada. '
          'Envie um PDF exportado de um editor de texto (Word, Google Docs, Canva).',
        );
      }

      return text;
    } finally {
      await document.dispose();
    }
  }
}
