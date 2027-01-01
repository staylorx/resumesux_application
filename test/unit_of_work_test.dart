// UnitOfWork contract — bible §5.5: the transaction seam sits on the
// operation. `UnitOfWork` is a function type taking a body and answering with
// the body's own result; there is no manual commit()/rollback() on the seam.

import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

void main() {
  test('UnitOfWork is a function type that wraps a body', () async {
    final steps = <String>[];

    TaskEither<Failure, T> recording<T>({
      required TaskEither<Failure, T> Function() body,
    }) {
      steps.add('begin');
      return body();
    }

    final UnitOfWork unitOfWork = recording;

    final result = await unitOfWork<int>(
      body: () => TaskEither<Failure, int>.right(42),
    ).run();

    steps.should.be(<String>['begin']);
    result.getOrElse((failure) => -1).should.be(42);
  });

  test('a body failure travels as a Left value, not an exception', () async {
    final UnitOfWork unitOfWork = _runBody;

    final result = await unitOfWork<int>(
      body: () =>
          TaskEither<Failure, int>.left(const ValidationFailure('bad input')),
    ).run();

    expect(result.isLeft(), isTrue);
    result.fold((failure) => failure.message, (_) => '').should.be('bad input');
  });
}

/// A no-op unit of work: runs the body and answers with its result.
TaskEither<Failure, T> _runBody<T>({
  required TaskEither<Failure, T> Function() body,
}) => body();
