const List<String> resumeExtensions = ['pdf'];
const int resumeMaxBytes = 10 * 1024 * 1024;

enum ResumeFileError { unsupportedType, empty, tooLarge }

String fileExtension(String name) {
  final dot = name.lastIndexOf('.');

  if (dot <= 0 || dot == name.length - 1) return '';

  return name.substring(dot + 1).toLowerCase();
}

ResumeFileError? validateResumeFile({required String name, required int sizeBytes}) {
  if (!resumeExtensions.contains(fileExtension(name))) {
    return ResumeFileError.unsupportedType;
  }

  if (sizeBytes <= 0) return ResumeFileError.empty;

  if (sizeBytes > resumeMaxBytes) return ResumeFileError.tooLarge;

  return null;
}

String resumeErrorMessage(ResumeFileError error) {
  switch (error) {
    case ResumeFileError.unsupportedType:
      return 'Formato não suportado. Envie um arquivo PDF.';
    case ResumeFileError.empty:
      return 'O arquivo está vazio. Escolha outro currículo.';
    case ResumeFileError.tooLarge:
      return 'O arquivo passa de ${resumeMaxBytes ~/ (1024 * 1024)} MB. Escolha um arquivo menor.';
  }
}

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';

  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';

  final megabytes = (bytes / (1024 * 1024)).toStringAsFixed(1);

  return '${megabytes.replaceAll('.', ',')} MB';
}