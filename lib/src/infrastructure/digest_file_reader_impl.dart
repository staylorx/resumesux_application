import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/services/digest_file_reader.dart';

/// [DigestFileReader] over `dart:io`.
///
/// The file system calls throw; this adapter boundary converts them to a
/// [ServiceFailure] value instead (bible §4.5, §4.8).
class DigestFileReaderImpl implements DigestFileReader {
  /// Creates a [DigestFileReaderImpl].
  const DigestFileReaderImpl();

  @override
  TaskEither<Failure, List<DigestMarkdownFile>> readMarkdownFiles({
    required String directory,
    bool recursive = false,
  }) {
    return TaskEither.tryCatch(
      () async {
        final dir = Directory(directory);
        if (!dir.existsSync()) {
          return <DigestMarkdownFile>[];
        }

        final separator = Platform.pathSeparator;
        final prefix = directory.endsWith(separator)
            ? directory
            : '$directory$separator';
        final files = dir
            .listSync(recursive: recursive)
            .whereType<File>()
            .where((file) => file.path.endsWith('.md'));

        final result = <DigestMarkdownFile>[];
        for (final file in files) {
          final relative = file.path.startsWith(prefix)
              ? file.path.substring(prefix.length)
              : file.path;
          result.add(
            DigestMarkdownFile(
              path: file.path,
              relativePath: relative.replaceAll(separator, '/'),
              content: await file.readAsString(),
            ),
          );
        }
        return result;
      },
      (error, stackTrace) => error is Failure
          ? error
          : ServiceFailure(
              'Failed to read markdown files from $directory: $error',
            ),
    );
  }
}
