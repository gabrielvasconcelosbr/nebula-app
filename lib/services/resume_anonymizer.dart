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

  // Títulos com letras espaçadas, como "E x p e r i ê n c i a"
  static final _spacedLetters = RegExp(
    r'^[ \t]*(?:\p{L} )+\p{L}[ \t]*$',
    multiLine: true,
    unicode: true,
  );

  // Nome de pessoa no começo da linha, como "Carlos Lima, Gerente"
  static final _leadingName = RegExp(
    r"^\s*\p{Lu}[\p{Ll}'-]+(?:\s+(?:(?:de|da|do|dos|das|e)\s+)?\p{Lu}[\p{Ll}'-]+){1,3}(?=\s*(?:[,|(–-]|$))",
    unicode: true,
  );

  static final _nameLine = RegExp(r"^[\p{L}\s.'-]+$", unicode: true);
  static final _spaces = RegExp(r'\s+');

  static const _headings = {
    'currículo', 'curriculo', 'curriculum vitae', 'curriculum', 'resumo', 'cv',
  };
  static const _referenceHeadings = {
    'recomendacao', 'recomendacoes', 'referencia', 'referencias',
    'reference', 'references',
  };
  static const _particles = {'de', 'da', 'do', 'dos', 'das', 'e'};
  static const _accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c', 'ñ': 'n',
  };

  /// [knownNames]: nomes que já sabemos que são do usuário (ex.: o nome do perfil).
  String anonymize(String text, {List<String> knownNames = const []}) {
    // 1. Junta títulos com letras espaçadas
    var result = text.replaceAllMapped(
      _spacedLetters,
      (match) => match[0]!.replaceAll(_spaces, ''),
    );

    // 2. Guarda as pistas de nome dos e-mails ANTES de apagá-los
    final emailNames = _namesFromEmails(result);

    // 3. Contatos, documentos e linhas pessoais
    result = result
        .replaceAll(_email, '[EMAIL]')
        .replaceAll(_url, '[LINK]')
        .replaceAll(_social, '[LINK]')
        .replaceAll(_cpf, '[CPF]')
        .replaceAll(_cep, '[CEP]')
        .replaceAll(_phone, '[TELEFONE]')
        .replaceAll(_personalLine, '[DADO PESSOAL]')
        .replaceAll(_addressLine, '[ENDEREÇO]');

    // 4. Nomes conhecidos (nome do perfil)
    for (final name in knownNames) {
      result = _removeName(result, name);
    }

    // 5. Regras que olham linha por linha
    var lines = result.split('\n');
    lines = _removeEmailNameLines(lines, emailNames);
    lines = _removeReferenceNames(lines);
    lines = _removeHeaderName(lines);

    return lines.join('\n');
  }

  /// "ana.souza@gmail.com" vira {"ana", "souza"}.
  Set<String> _namesFromEmails(String text) {
    final names = <String>{};
    for (final match in _email.allMatches(text)) {
      final user = match[0]!.split('@').first;
      for (final part in user.split(RegExp(r'[^a-zA-Z]+'))) {
        if (part.length >= 3) names.add(part.toLowerCase());
      }
    }
    return names;
  }

  /// Troca por [NOME] as linhas que parecem um nome e batem com o e-mail.
  List<String> _removeEmailNameLines(List<String> lines, Set<String> emailNames) {
    if (emailNames.isEmpty) return lines;

    return lines.map((line) {
      final trimmed = line.trim();
      if (!_looksLikeName(trimmed)) return line;

      final words = trimmed.split(_spaces);
      final matchesEmail = words.any((word) => emailNames.contains(_plain(word)));
      return matchesEmail ? '[NOME]' : line;
    }).toList();
  }

  /// Depois de um título de referências, remove o nome no começo das linhas.
  List<String> _removeReferenceNames(List<String> lines) {
    final result = [...lines];
    var remaining = 0;

    for (var i = 0; i < result.length; i++) {
      final trimmed = result[i].trim();

      if (_referenceHeadings.contains(_plain(trimmed).replaceAll(':', ''))) {
        remaining = 4;
        continue;
      }
      if (trimmed.isEmpty || remaining == 0) continue;

      // Uma linha de uma palavra só é um novo título: a seção acabou.
      if (!trimmed.contains(' ')) {
        remaining = 0;
        continue;
      }

      result[i] = result[i].replaceFirst(_leadingName, '[NOME]');
      remaining--;
    }

    return result;
  }

  /// Currículos quase sempre começam pelo nome: se uma das primeiras linhas
  /// parece um nome, ela é trocada por [NOME].
  List<String> _removeHeaderName(List<String> lines) {
    final result = [...lines];
    var checked = 0;

    for (var i = 0; i < result.length && checked < 3; i++) {
      final trimmed = result[i].trim();
      if (trimmed.isEmpty) continue;
      checked++;

      if (_headings.contains(trimmed.toLowerCase())) continue;
      if (trimmed.contains('[NOME]')) break;

      if (_looksLikeName(trimmed)) result[i] = '[NOME]';
      break;
    }

    return result;
  }

  /// Remove o nome completo e cada parte dele (ignorando "de", "da" etc.).
  String _removeName(String text, String fullName) {
    final name = fullName.trim();
    if (name.isEmpty) return text;

    var result = text.replaceAll(_wholeWord(name), '[NOME]');

    for (final part in name.split(_spaces)) {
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

  /// 2 a 5 palavras, só letras, até 60 caracteres.
  bool _looksLikeName(String line) {
    final words = line.split(_spaces);
    return words.length >= 2 &&
        words.length <= 5 &&
        line.length <= 60 &&
        _nameLine.hasMatch(line);
  }

  /// Minúsculas e sem acento: "Ítalo" vira "italo".
  String _plain(String text) =>
      text.toLowerCase().split('').map((c) => _accents[c] ?? c).join();
}