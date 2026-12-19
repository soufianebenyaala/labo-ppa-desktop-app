import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/utils/text_normalizer.dart';

void main() {
  group('normalize (prototype nrm)', () {
    const cases = {
      'PPA Métallique (châssis)': 'ppa metallique chassis',
      'Valplast / flexible': 'valplast flexible',
      '  N° de dossier ': 'n de dossier',
      'Réparation': 'reparation',
      'Œuvre Æsthétique': 'oeuvre aesthetique',
      'PPA-0001': 'ppa 0001',
      '': '',
    };

    for (final MapEntry(key: input, value: expected) in cases.entries) {
      test('"$input" → "$expected"', () {
        expect(TextNormalizer.normalize(input), expected);
      });
    }

    test('treats null as empty', () {
      expect(TextNormalizer.normalize(null), '');
    });

    test('compares labels regardless of accents and case', () {
      expect(TextNormalizer.sameText('PPA Résine', 'ppa resine'), isTrue);
      expect(TextNormalizer.sameText('PPA résine', 'Rebasage'), isFalse);
    });
  });

  group('normalizePersonName (prototype pkN)', () {
    test('ignores Dr, Docteur and Pr prefixes', () {
      expect(
        TextNormalizer.normalizePersonName('Dr Hela Trabelsi'),
        'hela trabelsi',
      );
      expect(
        TextNormalizer.normalizePersonName('Docteur Karim Ben Salah'),
        'karim ben salah',
      );
      expect(
        TextNormalizer.normalizePersonName('Pr. Nour Khelifi'),
        'nour khelifi',
      );
    });

    test('keeps names that only start with the same letters', () {
      expect(TextNormalizer.normalizePersonName('Drissi Amel'), 'drissi amel');
    });
  });
}
