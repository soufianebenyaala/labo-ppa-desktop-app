import 'package:flutter_test/flutter_test.dart';
import 'package:labo_ppa/core/errors/failures.dart';
import 'package:labo_ppa/core/errors/result.dart';

void main() {
  const failure = NotFoundFailure('job 42');

  group('Result', () {
    test('success exposes its value and no failure', () {
      const Result<int> result = Result.success(3);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 3);
      expect(result.failureOrNull, isNull);
    });

    test('failure exposes its failure and no value', () {
      const Result<int> result = Result.failure(failure);

      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);
    });

    test('fold calls the matching branch', () {
      const Result<int> ok = Success(2);
      const Result<int> ko = Err(failure);

      String describe(Result<int> r) => r.fold(
        onSuccess: (v) => 'value $v',
        onFailure: (f) => 'failure ${f.details}',
      );

      expect(describe(ok), 'value 2');
      expect(describe(ko), 'failure job 42');
    });

    test('map transforms successes and keeps failures', () {
      const Result<int> ok = Success(2);
      const Result<int> ko = Err(failure);

      expect(ok.map((v) => v * 10), const Success(20));
      expect(ko.map((v) => v * 10), const Err<int>(failure));
    });

    test('supports value equality', () {
      expect(const Success(1), const Success(1));
      expect(
        const Err<int>(failure),
        const Err<int>(NotFoundFailure('job 42')),
      );
      expect(const Success(1), isNot(const Success(2)));
    });
  });

  group('Failure', () {
    test('equality ignores cause and stack trace', () {
      final a = DatabaseFailure('disk full', cause: Exception('a'));
      final b = DatabaseFailure('disk full', cause: Exception('b'));

      expect(a, b);
    });

    test('validation failure compares field and code', () {
      expect(
        const ValidationFailure(
          field: 'patient',
          code: ValidationCode.required,
        ),
        isNot(
          const ValidationFailure(
            field: 'patient',
            code: ValidationCode.tooLong,
          ),
        ),
      );
    });
  });
}
