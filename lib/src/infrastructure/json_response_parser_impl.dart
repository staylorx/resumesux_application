import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/services/json_response_parser.dart';

/// [JsonResponseParser] over `dart:convert`.
///
/// The decoder throws `FormatException` on malformed input; this adapter
/// boundary owns that conversion and answers a [ParsingFailure] value instead
/// (bible §4.5, §4.8).
class JsonResponseParserImpl implements JsonResponseParser {
  /// Creates a [JsonResponseParserImpl].
  const JsonResponseParserImpl();

  @override
  Either<Failure, Map<String, dynamic>> parseObject(String raw) {
    final jsonStart = raw.indexOf('{');
    final jsonEnd = raw.lastIndexOf('}') + 1;
    if (jsonStart == -1 || jsonEnd == 0 || jsonEnd <= jsonStart) {
      return const Left(ParsingFailure('No JSON object found in response'));
    }
    return Either.tryCatch(
      () {
        final jsonString = raw.substring(jsonStart, jsonEnd);
        final decoded = jsonDecode(jsonString);
        if (decoded is! Map<String, dynamic>) {
          throw const ParsingFailure('AI response JSON was not an object');
        }
        return decoded;
      },
      (error, stackTrace) => error is Failure
          ? error
          : ParsingFailure('Failed to parse AI response as JSON: $error'),
    );
  }
}
