import 'package:fpdart/fpdart.dart';

import '../failure.dart';

/// A markdown file read out of a digest directory.
class DigestMarkdownFile {
  /// The path of the file on disk.
  final String path;

  /// The file's path relative to the digest section directory it was read
  /// from, always `/`-separated regardless of the platform.
  final String relativePath;

  /// The raw markdown content of the file.
  final String content;

  /// Creates a [DigestMarkdownFile].
  const DigestMarkdownFile({
    required this.path,
    required this.relativePath,
    required this.content,
  });
}

/// Service port for reading the markdown files of a digest directory.
///
/// Directory traversal and `dart:io` file access live behind this contract so
/// use cases never touch the file system or convert its exceptions (bible
/// §4.5, §4.8).
abstract class DigestFileReader {
  /// Reads every `.md` file under [directory].
  ///
  /// Returns an empty list when [directory] does not exist. With [recursive]
  /// true, subdirectories are searched as well.
  TaskEither<Failure, List<DigestMarkdownFile>> readMarkdownFiles({
    required String directory,
    bool recursive = false,
  });
}
