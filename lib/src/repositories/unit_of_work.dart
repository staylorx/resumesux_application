import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';

/// The transaction seam sits on the operation (bible §5.5): a function type
/// that takes a body and answers with the body's own `TaskEither<Failure, T>`.
///
/// The adapter runs the body inside its own transaction, committing on success
/// and undoing the writes on a `Left` failure — rollback is a value, not an
/// exception, so the failure type stays the caller's. There is no manual
/// `commit()`/`rollback()` and no transaction handle on the seam: the adapter
/// publishes the open unit for the duration of the body and clears it in a
/// `finally`. A store that cannot roll back is wired with a no-op
/// implementation at the composition root.
typedef UnitOfWork =
    TaskEither<Failure, T> Function<T>({
      required TaskEither<Failure, T> Function() body,
    });
