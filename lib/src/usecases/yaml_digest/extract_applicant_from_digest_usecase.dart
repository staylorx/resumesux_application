import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/applicant_repository.dart';
import 'package:resumesux_application/src/repositories/business/asset_repository.dart';
import 'package:resumesux_application/src/repositories/business/gig_repository.dart';
import 'package:resumesux_application/src/services/ai_service.dart';
import 'package:resumesux_application/src/services/digest_file_reader.dart';
import 'package:resumesux_application/src/services/handle_generator.dart';
import 'package:resumesux_application/src/services/json_response_parser.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for extracting an applicant from digest files
class ExtractApplicantFromDigestUseCase {
  /// The AI service used to extract data from digest files.
  final AiService aiService;

  /// The repository used to save extracted gigs.
  final GigRepository gigRepository;

  /// The repository used to save extracted assets.
  final AssetRepository assetRepository;

  /// The repository used to create the extracted applicant.
  final ApplicantRepository applicantRepository;

  /// Generates the handle for the new applicant.
  final HandleGenerator handleGenerator;

  /// The parser used to read the JSON object out of the AI response.
  final JsonResponseParser jsonResponseParser;

  /// Reads the markdown files of the digest directory.
  final DigestFileReader digestFileReader;

  /// Creates an [ExtractApplicantFromDigestUseCase] with the given dependencies.
  ExtractApplicantFromDigestUseCase({
    required this.aiService,
    required this.gigRepository,
    required this.assetRepository,
    required this.applicantRepository,
    required this.handleGenerator,
    required this.jsonResponseParser,
    required this.digestFileReader,
  });

  /// Extracts gigs and assets from the given digest path, saves them, and
  /// returns the generated handle for the resulting applicant.
  TaskEither<Failure, ApplicantHandle> call({
    required Applicant applicant,
    required String digestPath,
  }) {
    final handle = handleGenerator.generateApplicantHandle();
    return digestFileReader
        .readMarkdownFiles(directory: '$digestPath/gigs')
        .flatMap(_extractGigs)
        .flatMap(
          (gigs) => digestFileReader
              .readMarkdownFiles(
                directory: '$digestPath/assets',
                recursive: true,
              )
              .flatMap(_extractAssets)
              .flatMap(
                (assets) => applicantRepository
                    .create(
                      item: applicant.copyWith(gigs: gigs, assets: assets),
                    )
                    .map((_) => handle),
              ),
        );
  }

  TaskEither<Failure, List<Gig>> _extractGigs(List<DigestMarkdownFile> files) {
    return TaskEither.traverseListSeq<Failure, DigestMarkdownFile, Gig?>(
      files,
      (file) {
        return _extractGigData(
          file.content,
          file.path,
        ).map((data) => data == null ? null : _toGig(data));
      },
    ).map((gigs) => gigs.whereType<Gig>().toList());
  }

  Gig _toGig(Map<String, dynamic> data) => Gig(
    title: data['title'] as String? ?? 'Unknown',
    concern: data['concern'] != null
        ? Concern(name: data['concern'] as String)
        : null,
    location: data['location'] as String?,
    dates: data['dates'] as String?,
    achievements: (data['achievements'] as List<dynamic>?)?.cast<String>(),
  );

  TaskEither<Failure, List<Asset>> _extractAssets(
    List<DigestMarkdownFile> files,
  ) {
    return TaskEither.traverseListSeq<Failure, DigestMarkdownFile, Asset?>(
      files,
      (file) {
        return _extractAssetData(file.content, file.path).map((data) {
          if (data == null) {
            return null;
          }
          final tagStrings =
              (data['tags'] as List<dynamic>?)?.cast<String>() ??
              [_getAssetType(relativePath: file.relativePath)];
          final tags = Tags.fromList(tagStrings);
          return Asset(tags: tags, content: file.content);
        });
      },
    ).map((assets) => assets.whereType<Asset>().toList());
  }

  TaskEither<Failure, Map<String, dynamic>?> _extractGigData(
    String content,
    String path,
  ) {
    final prompt =
        '''
Please analyze the following gig/work experience content and extract the following information in JSON format:

- title: The job title
- concern: The company or organization name
- location: The job location
- dates: The employment dates
- achievements: List of achievements or responsibilities

File path: $path
The file path may contain information about the company, job title, location, etc. Use this to infer missing details if the content is ambiguous.

Return only valid JSON like:
{
  "title": "Software Engineer",
  "concern": "Tech Company Inc.",
  "location": "San Francisco, CA",
  "dates": "Jan 2020 - Dec 2022",
  "achievements": ["Developed new features", "Improved performance"]
}

Do your best, but if information is absolutely not present, use 'Unknown' for strings or empty list for achievements. Make no assumptions beyond the content provided and the file path.

Gig content:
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
