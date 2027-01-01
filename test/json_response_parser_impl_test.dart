// JsonResponseParserImpl contract — the adapter boundary converts the throwing
// `dart:convert` decoder into a Failure value (bible §4.5, §4.8).

import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/infrastructure/json_response_parser_impl.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

void main() {
  const parser = JsonResponseParserImpl();

  test('parses the first JSON object out of surrounding output', () {
    final raw = 'Sure! Here it is:\n```json\n{"title": "Engineer"}\n```';

    final result = parser.parseObject(raw);

    result.isRight().should.be(true);
    final parsed = result.getOrElse((_) => <String, dynamic>{});
    (parsed['title'] as String).should.be('Engineer');
  });

  test('returns a ParsingFailure when no JSON object is present', () {
    final result = parser.parseObject('no braces here');

    result.isLeft().should.be(true);
    final failure = result.fold(
      (failure) => failure,
      (_) => const ValidationFailure('unexpected right'),
    );
    failure.should.beAssignableTo<ParsingFailure>();
  });

  test('converts malformed JSON to a ParsingFailure instead of throwing', () {
    final result = parser.parseObject('{"title": }');

    result.isLeft().should.be(true);
    final failure = result.fold(
      (failure) => failure,
      (_) => const ValidationFailure('unexpected right'),
    );
    failure.should.beAssignableTo<ParsingFailure>();
  });
}
