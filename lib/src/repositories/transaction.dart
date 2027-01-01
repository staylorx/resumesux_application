/// Abstract transaction interface for database operations.
abstract class Transaction {
  /// Gets the opaque, driver-specific database handle for the transaction.
  Object get db;
}
