// Handle-parameter boundary — a handle in business code (`lib/src/usecases/`)
// is named qualified by its entity (`applicantHandle`, `jobReqHandle`), never
// bare `handle` or `id` in a signature (bible §1.5). Repository contracts keep
// the generic `{required TH handle}` per `DEVIATIONS.md` entry 3, so the scan
// is scoped to the use-case ring.

import 'dart:io';

import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

void main() {
  test('no use-case parameter names a handle bare', () {
    final files = Directory('lib/src/usecases')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    files.isNotEmpty.should.be(true);
    final bare = RegExp(r'\bString\s+(handle|id)\b');
    final offenders = <String>[];
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (bare.hasMatch(lines[i])) {
          offenders.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    offenders.should.beEmpty();
  });
}
