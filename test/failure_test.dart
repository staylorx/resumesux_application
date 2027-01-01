// Failure hierarchy contract — bible §4.2.
//
// The root `Failure` is open (`abstract base`) so a consuming layer's own
// failure family extends it; the application layer's own leaves are closed
// under the `sealed` `ApplicationFailure` set, so a `switch` over it is
// exhaustive; equality is by `message` and comes from the root.

import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

/// A consuming layer's own failure family member — compiles only because the
/// root is open (`abstract base`), never `sealed`.
final class _ConsumerFailure extends Failure {
  const _ConsumerFailure(super.message);
}

String _describe(ApplicationFailure failure) => switch (failure) {
  DatabaseFailure() => 'database',
  ValidationFailure() => 'validation',
  NotFoundFailure() => 'not-found',
  PermissionFailure() => 'permission',
  ServiceFailure() => 'service',
  NetworkFailure() => 'network',
  ParsingFailure() => 'parsing',
  DatabaseConnectionFailure() => 'db-connection',
  DatabaseReadFailure() => 'db-read',
  DatabaseWriteFailure() => 'db-write',
  DatabaseConstraintFailure() => 'db-constraint',
  DataParsingFailure() => 'data-parsing',
  PlatformFailure() => 'platform',
  EnvironmentFailure() => 'environment',
  ConfigPathFailure() => 'config-path',
};

void main() {
  test('a consuming layer can extend the open Failure root', () {
    const failure = _ConsumerFailure('consumer side');
    failure.should.beAssignableTo<Failure>();
    failure.message.should.be('consumer side');
  });

  test('every application leaf extends the sealed ApplicationFailure set', () {
    const leaves = <ApplicationFailure>[
      DatabaseFailure('m'),
      ValidationFailure('m'),
      NotFoundFailure('m'),
      PermissionFailure('m'),
      ServiceFailure('m'),
      NetworkFailure('m'),
      ParsingFailure('m'),
      DatabaseConnectionFailure('m'),
      DatabaseReadFailure('m'),
      DatabaseWriteFailure('m'),
      DatabaseConstraintFailure('m'),
      DataParsingFailure('m'),
      PlatformFailure('m'),
      EnvironmentFailure('m'),
      ConfigPathFailure('m'),
    ];
    leaves.length.should.be(15);
    for (final leaf in leaves) {
      leaf.should.beAssignableTo<Failure>();
    }
  });

  test('an exhaustive switch covers every leaf with no default arm', () {
    _describe(const ServiceFailure('m')).should.be('service');
    _describe(const ConfigPathFailure('m')).should.be('config-path');
  });

  test('equality is by message and comes from the root', () {
    const a = ServiceFailure('boom');
    const b = ServiceFailure('boom');
    const c = ServiceFailure('different');

    a.should.be(b);
    a.hashCode.should.be(b.hashCode);
    a.should.not.be(c);
  });

  test('different failure types with the same message are not equal', () {
    const service = ServiceFailure('boom');
    const network = NetworkFailure('boom');

    service.should.not.be(network);
  });
}
