import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  group('Result', () {
    test('Ok exposes value and no failure', () {
      const result = Result<int>.ok(42);
      expect(result.isOk, isTrue);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);
    });

    test('Err exposes failure and no value', () {
      const failure = ServerFailure();
      const result = Result<int>.err(failure);
      expect(result.isErr, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, failure);
    });

    test('when dispatches to the matching branch', () {
      const ok = Result<int>.ok(1);
      const err = Result<int>.err(NotFoundFailure());

      expect(ok.when(ok: (v) => 'ok:$v', err: (f) => 'err'), 'ok:1');
      expect(
        err.when(ok: (v) => 'ok', err: (f) => 'err:${f.message}'),
        'err:Not found',
      );
    });

    test('map transforms the success value only', () {
      const ok = Result<int>.ok(2);
      const err = Result<int>.err(UnknownFailure());

      expect(ok.map((v) => v * 10).valueOrNull, 20);
      expect(err.map((v) => v * 10).isErr, isTrue);
    });
  });
}
