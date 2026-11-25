/// Nosso objetivo aqui é remover dados pessoais do texto do currículo antes de enviá-lo à IA.
class ResumeAnonymizer {
  const ResumeAnonymizer();

  // Contatos
  static final _email = RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+');
  static final _url = RegExp(r'(?:https?://|www\.)\S+', caseSensitive: false);
  static final _social = RegExp(
    r'(?:[\w-]+\.)*(?:linkedin|github|gitlab|behance|instagram|facebook|wa)\.(?:com|me)(?:\.br)?(?:/\S*)?',
    caseSensitive: false,
  );
  static final _phone = RegExp(
    r'(?<!\w)(?:\+?55[\s-]?)?\(?\d{2}\)?[\s-]?9?[\s-]?\d{4}[\s-]?\d{4}(?!\d)',
  );

  // Documentos
  static final _cpf = RegExp(r'(?<!\d)\d{3}\.\d{3}\.\d{3}-\d{2}(?!\d)');
  static final _cep = RegExp(r'(?<!\d)\d{5}-\d{3}(?!\d)');

  // Linhas inteiras com dados pessoais
  static final _personalLine = RegExp(
    r'^.*(?<![\p{L}\p{N}])(?:data de nascimento|nascimento|idade|estado civil|cnh|rg)(?![\p{L}\p{N}])\s*:.*$',
    caseSensitive: false,
    multiLine: true,
    unicode: true,
  );
  static final _addressLine = RegExp(
    r'^.*(?<![\p{L}\p{N}])(?:rua|r\.|avenida|av\.|travessa|alameda|rodovia|estrada|praça|praca|bairro|endereço|endereco)(?![\p{L}\p{N}]).*$',
    caseSensitive: false,
    multiLine: true,
    unicode: true,
  );

  // Nome
  static const _headings = {
    'currículo',
    'curriculo',
    'curriculum vitae',
    'curriculum',
    'resumo',
    'cv',
  };
  static const _particles = {'de', 'da', 'do', 'dos', 'das', 'e'};
  static final _nameLine = RegExp(r"^[\p{L}\s.'-]+$", unicode: true);

  /// [knownNames]: nomes que já sabemos que são do usuário (ex.: o nome do perfil).
  String anonymize(String text, {List<String> knownNames = const []}) {
    var result = text
        .replaceAll(_email, '[EMAIL]')
        .replaceAll(_url, '[LINK]')
        .replaceAll(_social, '[LINK]')
        .replaceAll(_cpf, '[CPF]')
        .replaceAll(_cep, '[CEP]')
        .replaceAll(_phone, '[TELEFONE]')
        .replaceAll(_personalLine, '[DADO PESSOAL]')
        .replaceAll(_addressLine, '[ENDEREÇO]');

    for (final name in knownNames) {
      result = _removeName(result, name);
    }

    return _removeHeaderName(result);
  }

  /// Remove o nome completo e cada parte dele (ignorando "de", "da" etc.).
  String _removeName(String text, String fullName) {
    final name = fullName.trim();
    if (name.isEmpty) return text;

    var result = text.replaceAll(_wholeWord(name), '[NOME]');

    for (final part in name.split(RegExp(r'\s+'))) {
      if (part.length < 3 || _particles.contains(part.toLowerCase())) continue;
      result = result.replaceAll(_wholeWord(part), '[NOME]');
    }

    return result;
  }

  /// Encontra a palavra exata, sem pegar pedaços de outras palavras.
  RegExp _wholeWord(String word) => RegExp(
    r'(?<![\p{L}\p{N}])' + RegExp.escape(word) + r'(?![\p{L}\p{N}])',
    caseSensitive: false,
    unicode: true,
  );

  /// Currículos quase sempre começam pelo nome: se uma das primeiras linhas
  /// parece um nome (2 a 5 palavras, só letras), ela é trocada por [NOME].
  String _removeHeaderName(String text) {
    final lines = text.split('\n');
    var checked = 0;

    for (var i = 0; i < lines.length && checked < 3; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      checked++;

      if (_headings.contains(line.toLowerCase())) continue;
      if (line.contains('[NOME]')) break;

      final words = line.split(RegExp(r'\s+'));
      final looksLikeName =
          words.length >= 2 &&
          words.length <= 5 &&
          line.length <= 60 &&
          _nameLine.hasMatch(line);

      if (looksLikeName) lines[i] = '[NOME]';
      break;
    }

    return lines.join('\n');
  }
}
