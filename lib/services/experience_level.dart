import '../models/resume_profile.dart';

/// Calcula o nível pela soma dos períodos de experiência prática.
/// O Gemini só extrai as datas; a conta é feita aqui, no código.
class ExperienceLevel {
  const ExperienceLevel();

  static final _date = RegExp(r'^(\d{4})-(\d{2})$');

  /// Total de meses de experiência, contando uma vez só os períodos sobrepostos.
  int totalMonths(List<dynamic>? experiences, {DateTime? today}) {
    final now = today ?? DateTime.now();
    final currentMonth = now.year * 12 + now.month;
    final periods = <List<int>>[];

    for (final item in experiences ?? const []) {
      if (item is! Map) continue;

      final start = _toMonth(item['start']);
      if (start == null) continue;

      // "end" vazio significa que a experiência continua até hoje.
      var end = _toMonth(item['end']) ?? currentMonth;
      if (end > currentMonth) end = currentMonth;
      if (end < start) continue;

      periods.add([start, end]);
    }

    periods.sort((a, b) => a[0].compareTo(b[0]));

    var total = 0;
    var blockStart = -1;
    var blockEnd = -1;

    for (final period in periods) {
      if (blockStart == -1) {
        blockStart = period[0];
        blockEnd = period[1];
      } else if (period[0] <= blockEnd) {
        // Sobreposição: estende o bloco atual em vez de somar de novo.
        if (period[1] > blockEnd) blockEnd = period[1];
      } else {
        total += blockEnd - blockStart + 1;
        blockStart = period[0];
        blockEnd = period[1];
      }
    }

    if (blockStart != -1) total += blockEnd - blockStart + 1;
    return total;
  }

  /// Menos de 1 ano: iniciante. De 1 a 3 anos: intermediário. Mais: avançado.
  SkillLevel levelFor(int months) {
    if (months < 12) return SkillLevel.beginner;
    if (months <= 36) return SkillLevel.intermediate;
    return SkillLevel.advanced;
  }

  /// "2025-08" vira um número de meses (ano * 12 + mês), fácil de comparar.
  int? _toMonth(Object? value) {
    if (value is! String) return null;

    final match = _date.firstMatch(value.trim());
    if (match == null) return null;

    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    if (month < 1 || month > 12) return null;

    return year * 12 + month;
  }
}