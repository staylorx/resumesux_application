// Naming boundary — the package spells the type suffix `UseCase`, never
// `Usecase` (bible §1.4/§2: `Every *UseCase`, e.g. `GetAccountUseCase`).

import 'dart:io';

import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

void main() {
  test('no identifier in lib/ spells UseCase as Usecase', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].contains('Usecase')) {
          offenders.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    offenders.should.beEmpty();
  });
}
