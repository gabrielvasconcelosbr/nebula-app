import 'package:flutter101/services/resume_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fileExtension', () {
    test('lê a extensão em minúsculas', () {
      expect(fileExtension('curriculo.pdf'), 'pdf');
      expect(fileExtension('CURRICULO.PDF'), 'pdf');
      expect(fileExtension('Meu.Curriculo.Final.DOCX'), 'docx');
    });

    test('nomes sem extensão devolvem vazio', () {
      expect(fileExtension('curriculo'), '');
      expect(fileExtension('.pdf'), '');
      expect(fileExtension('termina.'), '');
      expect(fileExtension(''), '');
    });
  });

  group('validateResumeFile', () {
    test('aceita PDF dentro do limite', () {
      expect(validateResumeFile(name: 'cv.pdf', sizeBytes: 248 * 1024), isNull);
      expect(validateResumeFile(name: 'CV.PDF', sizeBytes: 1024), isNull);
    });

    test('recusa formatos que não são PDF', () {
      expect(validateResumeFile(name: 'cv.txt', sizeBytes: 1024), ResumeFileError.unsupportedType);
      expect(validateResumeFile(name: 'cv.docx', sizeBytes: 1024), ResumeFileError.unsupportedType);
      expect(validateResumeFile(name: 'cv.doc', sizeBytes: 1024), ResumeFileError.unsupportedType);
      expect(validateResumeFile(name: 'foto.png', sizeBytes: 1024), ResumeFileError.unsupportedType);
      expect(validateResumeFile(name: 'semextensao', sizeBytes: 1024), ResumeFileError.unsupportedType);
    });

    test('recusa arquivo vazio', () {
      expect(validateResumeFile(name: 'cv.pdf', sizeBytes: 0), ResumeFileError.empty);
    });

    test('aceita exatamente o limite e recusa um byte acima', () {
      expect(validateResumeFile(name: 'cv.pdf', sizeBytes: resumeMaxBytes), isNull);
      expect(
        validateResumeFile(name: 'cv.pdf', sizeBytes: resumeMaxBytes + 1),
        ResumeFileError.tooLarge,
      );
    });

    test('o formato tem prioridade sobre o tamanho', () {
      expect(validateResumeFile(name: 'cv.txt', sizeBytes: 0), ResumeFileError.unsupportedType);
    });
  });

  group('resumeErrorMessage', () {
    test('todo erro tem uma mensagem', () {
      for (final error in ResumeFileError.values) {
        expect(resumeErrorMessage(error), isNotEmpty, reason: error.name);
      }
    });

    test('a mensagem de tamanho cita o limite', () {
      expect(resumeErrorMessage(ResumeFileError.tooLarge), contains('10 MB'));
    });

    test('a mensagem de formato cita só o PDF', () {
      final message = resumeErrorMessage(ResumeFileError.unsupportedType);

      expect(message, contains('PDF'));
      expect(message, isNot(contains('DOCX')));
    });

    test('só o PDF está na lista de formatos aceitos', () {
      expect(resumeExtensions, ['pdf']);
    });
  });

  group('formatFileSize', () {
    test('bytes', () {
      expect(formatFileSize(0), '0 B');
      expect(formatFileSize(1023), '1023 B');
    });

    test('quilobytes arredondados', () {
      expect(formatFileSize(1024), '1 KB');
      expect(formatFileSize(248 * 1024), '248 KB');
    });

    test('megabytes com vírgula', () {
      expect(formatFileSize(1536 * 1024), '1,5 MB');
      expect(formatFileSize(10 * 1024 * 1024), '10,0 MB');
    });
  });
}
