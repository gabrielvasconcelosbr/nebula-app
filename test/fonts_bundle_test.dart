import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

const Map<int, String> _weightNames = {
  100: 'Thin',
  200: 'ExtraLight',
  300: 'Light',
  400: 'Regular',
  500: 'Medium',
  600: 'SemiBold',
  700: 'Bold',
  800: 'ExtraBold',
  900: 'Black',
};

Set<int> usedWeights() {
  final used = <int>{};
  final pattern = RegExp(r'FontWeight\.(w[1-9]00|bold|normal)');

  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;

    for (final match in pattern.allMatches(entity.readAsStringSync())) {
      final token = match.group(1)!;

      if (token == 'bold') {
        used.add(700);
      } else if (token == 'normal') {
        used.add(400);
      } else {
        used.add(int.parse(token.substring(1)));
      }
    }
  }

  return used;
}

void main() {
  const folder = 'assets/google_fonts';

  group('fontes embutidas', () {
    test('Poppins nos quatro pesos usados e Unbounded nos dois usados', () {
      const expected = [
        'Poppins-Light.ttf',
        'Poppins-Regular.ttf',
        'Poppins-Medium.ttf',
        'Poppins-SemiBold.ttf',
        'Unbounded-Light.ttf',
        'Unbounded-Regular.ttf',
      ];

      for (final name in expected) {
        final file = File('$folder/$name');

        expect(file.existsSync(), isTrue, reason: name);
        expect(file.lengthSync(), greaterThan(10000), reason: name);
      }
    });

    test('as licenças acompanham as fontes', () {
      for (final name in ['OFL-Poppins.txt', 'OFL-Unbounded.txt']) {
        expect(File('$folder/$name').existsSync(), isTrue, reason: name);
      }
    });

    test('o pubspec lista a pasta de fontes', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains('assets/google_fonts/'));
    });

    test('todo peso de fonte usado no código tem arquivo de Poppins', () {
      for (final weight in usedWeights()) {
        final name = _weightNames[weight]!;

        expect(
          File('$folder/Poppins-$name.ttf').existsSync(),
          isTrue,
          reason: 'peso $weight sem o arquivo Poppins-$name.ttf',
        );
      }
    });
  });
}
