import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/errors/failure_messages.dart';
import 'package:labo_ppa/core/errors/failures.dart';

void main() {
  group('failureMessage', () {
    test('names the duplicate dossier number', () {
      expect(
        failureMessage(const DuplicateDossierNumberFailure('PPA-0007')),
        'Le numéro de dossier « PPA-0007 » existe déjà.',
      );
    });

    test('maps every validation code to a French message', () {
      for (final code in ValidationCode.values) {
        final message = failureMessage(
          ValidationFailure(field: 'any', code: code),
        );
        expect(message, isNotEmpty, reason: code.name);
      }
      expect(
        failureMessage(
          const ValidationFailure(
            field: 'patient',
            code: ValidationCode.required,
          ),
        ),
        'Ce champ est obligatoire.',
      );
    });

    test('never exposes technical details to the user', () {
      final failures = <Failure>[
        const NotFoundFailure('SELECT * FROM jobs'),
        const DatabaseFailure('SqliteException(19)'),
        const FileAccessFailure('EACCES'),
        const ImportFormatFailure('bad zip'),
        const BackupFormatFailure('missing data'),
        const UnsupportedBackupVersionFailure(
          foundVersion: 9,
          maxSupportedVersion: 1,
        ),
        const UnexpectedFailure('StateError'),
      ];

      for (final failure in failures) {
        expect(failureMessage(failure), isNot(contains(failure.details)));
      }
    });

    test('includes the path for file access failures when known', () {
      expect(
        failureMessage(
          const FileAccessFailure('denied', path: r'C:\Sauvegardes\a.json'),
        ),
        contains(r'C:\Sauvegardes\a.json'),
      );
    });
  });
}
