import 'package:fpdart/fpdart.dart';

import '../failure.dart';

/// Service port for extracting a JSON object from raw model output.
///
/// Parsing lives behind this contract so the throwing `dart:convert` decoder is
/// converted to a [Failure] at the adapter boundary, never inside a use case
/// (bible §4.5, §4.8).
abstract class JsonResponseParser {
  /// Returns the first `{...}` JSON object in [raw] as a map, or a
  /// [ParsingFailure] when [raw] contains no valid JSON object.
  Either<Failure, Map<String, dynamic>> parseObject(String raw);
}
