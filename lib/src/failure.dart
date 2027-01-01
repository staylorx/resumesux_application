import 'package:equatable/equatable.dart';

/// The shared, open failure root for the ResumesUX layers: every failure is a
/// typed value carrying a [message], the functional error style built on the
/// `Either`/`TaskEither` types from the `fpdart` package.
///
/// The root is open (`abstract base`) so a consuming layer's own failure family
/// can extend it and travel the same channel; equality is by [message] and
/// comes from here, so leaves declare no equality of their own.
abstract base class Failure with Equatable {
  /// The error message describing the failure.
  final String message;

  /// Creates a [Failure] with the given [message].
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Every way this application layer itself can fail — a closed set, so a
/// `switch` over it is exhaustive. Leaves are `final`; adding one is a
/// breaking change for a consumer that switches exhaustively.
sealed class ApplicationFailure extends Failure {
  /// Creates an [ApplicationFailure] with the given [message].
  const ApplicationFailure(super.message);
}

/// A [Failure] representing an error that occurred while interacting with a
/// database.
final class DatabaseFailure extends ApplicationFailure {
  /// Creates a [DatabaseFailure] with the given [message].
  const DatabaseFailure(super.message);
}

/// A [Failure] representing a validation error, such as invalid input data.
final class ValidationFailure extends ApplicationFailure {
  /// Creates a [ValidationFailure] with the given [message].
  const ValidationFailure(super.message);
}

/// A [Failure] representing that a requested resource could not be found.
final class NotFoundFailure extends ApplicationFailure {
  /// Creates a [NotFoundFailure] with the given [message].
  const NotFoundFailure(super.message);
}

/// A [Failure] representing that the current user lacks the required
/// permissions to perform an operation.
final class PermissionFailure extends ApplicationFailure {
  /// Creates a [PermissionFailure] with the given [message].
  const PermissionFailure(super.message);
}

/// A [Failure] representing an unexpected error from a service or service
/// layer.
final class ServiceFailure extends ApplicationFailure {
  /// Creates a [ServiceFailure] with the given [message].
  const ServiceFailure(super.message);
}

/// A [Failure] representing a network error, such as a lost connection.
final class NetworkFailure extends ApplicationFailure {
  /// Creates a [NetworkFailure] with the given [message].
  const NetworkFailure(super.message);
}

/// A [Failure] representing an error that occurred while parsing data.
final class ParsingFailure extends ApplicationFailure {
  /// Creates a [ParsingFailure] with the given [message].
  const ParsingFailure(super.message);
}

/// A [Failure] representing an error that occurred while establishing a
/// database connection.
final class DatabaseConnectionFailure extends ApplicationFailure {
  /// Creates a [DatabaseConnectionFailure] with the given [message].
  const DatabaseConnectionFailure(super.message);
}

/// A [Failure] representing an error that occurred while reading from a
/// database.
final class DatabaseReadFailure extends ApplicationFailure {
  /// Creates a [DatabaseReadFailure] with the given [message].
  const DatabaseReadFailure(super.message);
}

/// A [Failure] representing an error that occurred while writing to a
/// database.
final class DatabaseWriteFailure extends ApplicationFailure {
  /// Creates a [DatabaseWriteFailure] with the given [message].
  const DatabaseWriteFailure(super.message);
}

/// A [Failure] representing a violation of a database constraint.
final class DatabaseConstraintFailure extends ApplicationFailure {
  /// Creates a [DatabaseConstraintFailure] with the given [message].
  const DatabaseConstraintFailure(super.message);
}

/// A [Failure] representing an error that occurred while parsing data.
final class DataParsingFailure extends ApplicationFailure {
  /// Creates a [DataParsingFailure] with the given [message].
  const DataParsingFailure(super.message);
}

/// A [Failure] representing an error from the underlying platform.
final class PlatformFailure extends ApplicationFailure {
  /// Creates a [PlatformFailure] with the given [message].
  const PlatformFailure(super.message);
}

/// A [Failure] representing an error related to the runtime environment.
final class EnvironmentFailure extends ApplicationFailure {
  /// Creates an [EnvironmentFailure] with the given [message].
  const EnvironmentFailure(super.message);
}

/// A [Failure] representing an error related to a configuration path.
final class ConfigPathFailure extends ApplicationFailure {
  /// Creates a [ConfigPathFailure] with the given [message].
  const ConfigPathFailure(super.message);
}
