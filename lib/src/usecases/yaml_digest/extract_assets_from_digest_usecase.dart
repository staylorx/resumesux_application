import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/asset_repository.dart';
import 'package:resumesux_application/src/services/ai_service.dart';
import 'package:resumesux_application/src/services/digest_file_reader.dart';
import 'package:resumesux_application/src/services/json_response_parser.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for extracting assets from digest markdown files.
class ExtractAssetsFromDigestUsecase {
  /// The AI service used to extract asset data from file content.
  final AiService aiService;

  /// The repository used to save the extracted assets.
  final AssetRepository assetRepository;

  /// The parser used to read the JSON object out of the AI response.
  final JsonResponseParser jsonResponseParser;

  /// Reads the markdown files of the digest directory.
  final DigestFileReader digestFileReader;

  /// Creates a new instance of [ExtractAssetsFromDigestUsecase].
  ExtractAssetsFromDigestUsecase({
    required this.aiService,
    required this.assetRepository,
    required this.jsonResponseParser,
    required this.digestFileReader,
  });

  /// Extracts assets from the digest path and saves them to the repository.
  TaskEither<Failure, Unit> call({required String digestPath}) {
    return digestFileReader
        .readMarkdownFiles(directory: '$digestPath/assets', recursive: true)
        .flatMap(_extractAndSaveAssets);
  }

  TaskEither<Failure, Unit> _extractAndSaveAssets(
    List<DigestMarkdownFile> files,
  ) {
    return TaskEither.traverseListSeq<Failure, DigestMarkdownFile, Unit>(files, (
      file,
    ) {
      return _extractAssetData(file.content, file.path).flatMap((data) {
        if (data == null) {
          return TaskEither.right(unit);
        }
        final tagStrings =
            (data['tags'] as List<dynamic>?)?.cast<String>() ??
            [_getAssetType(relativePath: file.relativePath)];
        final tags = Tags.fromList(tagStrings);
        final asset = Asset(tags: tags, content: file.content);

        // Save to repository; a save failure does not stop the remaining files.
        return assetRepository
            .create(item: asset)
            .map((_) => unit)
            .orElse((_) => TaskEither.right(unit));
      });
    }).map((_) => unit);
  }

  TaskEither<Failure, Map<String, dynamic>?> _extractAssetData(
    String content,
    String path,
  ) {
    final prompt =
        '''
Please analyze the following asset content and extract the following information in JSON format:

- tags: List of tags describing the asset

File path: $path
The file path may contain information about the asset type, etc. Use this to infer tags if the content is ambiguous.

Return only valid JSON like:
{
  "tags": ["certifications", "experience"]
}

Do your best, but if information is absolutely not present, use appropriate tags based on the file path.

Asset content:
$content
''';

    return aiService
        .generateContent(prompt: prompt)
        .flatMap((aiResponse) {
          return jsonResponseParser
              .parseObject(aiResponse)
              .fold<TaskEither<Failure, Map<String, dynamic>?>>(
                (_) => TaskEither.right(null),
                (data) => TaskEither.right(data),
              );
        })
        .orElse((_) => TaskEither.right(null));
  }

  String _getAssetType({required String relativePath}) {
    final nextPart = relativePath.split('/').first;
    if (nextPart.contains('.')) {
      // It's a file, get the name without extension
      return nextPart.split('.').first;
    }
    // It's a subdirectory
    return nextPart;
  }
}
