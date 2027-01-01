// DigestFileReaderImpl — the adapter boundary that owns `dart:io` traversal of
// a digest directory and converts its exceptions into Failure values
// (bible §4.5, §4.8).

import 'dart:io';

import 'package:resumesux_application/src/infrastructure/digest_file_reader_impl.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

void main() {
  const reader = DigestFileReaderImpl();
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('rsx_digest_');
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  void write(String relativePath, String content) {
    final file = File(
      '${root.path}${Platform.pathSeparator}'
      '${relativePath.replaceAll('/', Platform.pathSeparator)}',
    );
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  group('Given DigestFileReaderImpl', () {
    group('When the directory holds markdown and other files', () {
      test('Then it reads only the markdown files', () async {
        write('gigs/a.md', '# A');
        write('gigs/b.md', '# B');
        write('gigs/notes.txt', 'ignored');

        final result = await reader
            .readMarkdownFiles(directory: '${root.path}/gigs')
            .run();

        result.isRight().should.be(true);
        final files = result.getOrElse((_) => []);
        files.length.should.be(2);
        files.map((f) => f.relativePath).should.contain('a.md');
        files
            .firstWhere((f) => f.relativePath == 'a.md')
            .content
            .should
            .be('# A');
      });
    });

    group('When a subdirectory sits below the directory', () {
      test('Then non-recursive skips it and recursive reads it', () async {
        write('assets/summary.md', '# Summary');
        write('assets/skills/tech.md', '# Tech');

        final shallow = await reader
            .readMarkdownFiles(directory: '${root.path}/assets')
            .run();
        final deep = await reader
            .readMarkdownFiles(
              directory: '${root.path}/assets',
              recursive: true,
            )
            .run();

        shallow.isRight().should.be(true);
        deep.isRight().should.be(true);
        shallow.getOrElse((_) => []).length.should.be(1);
        final deepFiles = deep.getOrElse((_) => []);
        deepFiles.length.should.be(2);
        deepFiles.map((f) => f.relativePath).should.contain('skills/tech.md');
      });
    });

    group('When the directory does not exist', () {
      test('Then it answers an empty list', () async {
        final result = await reader
            .readMarkdownFiles(directory: '${root.path}/missing')
            .run();

        result.isRight().should.be(true);
        result.getOrElse((_) => []).length.should.be(0);
      });
    });

    group('When the path is a file, not a directory', () {
      test('Then it answers an empty list instead of throwing', () async {
        write('plain.txt', 'x');

        final result = await reader
            .readMarkdownFiles(directory: '${root.path}/plain.txt')
            .run();

        result.isRight().should.be(true);
        result.getOrElse((_) => []).length.should.be(0);
      });
    });
  });
}
