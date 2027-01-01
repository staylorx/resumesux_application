/// Abstract interface for database operations to allow swapping implementations (e.g., Sembast, Hive, SQLite).
/// Tied to the application layer here — moving it out is tracked on the backlog/ board.
abstract class DatabaseService {
  /// Initializes the database.
  Future<void> initialize();

  /// Stores a value in the specified store with the given key.
  Future<void> put({
    required String storeName,
    required String key,
    required Map<String, dynamic> value,
    Object? transaction,
  });

  /// Retrieves a value from the specified store by key.
  Future<Map<String, dynamic>?> get({
    required String storeName,
    required String key,
    Object? transaction,
  });

  /// Finds all records in the specified store.
  Future<List<Map<String, dynamic>>> find({
    required String storeName,
    Object? transaction,
  });

  /// Drops the specified store.
  Future<void> drop({required String storeName, Object? transaction});

  /// Deletes a record from the specified store by key.
  Future<void> delete({
    required String storeName,
    required String key,
    Object? transaction,
  });
}
