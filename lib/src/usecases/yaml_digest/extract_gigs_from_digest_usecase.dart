import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/gig_repository.dart';
import 'package:resumesux_application/src/services/ai_service.dart';
import 'package:resumesux_application/src/services/digest_file_reader.dart';
import 'package:resumesux_application/src/services/json_response_parser.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for extracting gigs from digest markdown files.
class ExtractGigsFromDigestUsecase {
  /// The AI service used to extract gig data from file content.
  final AiService aiService;

  /// The repository used to save the extracted gigs.
  final GigRepository gigRepository;

  /// The parser used to read the JSON object out of the AI response.
  final JsonResponseParser jsonResponseParser;

  /// Reads the markdown files of the digest directory.
  final DigestFileReader digestFileReader;

  /// Creates a new instance of [ExtractGigsFromDigestUsecase].
  ExtractGigsFromDigestUsecase({
    required this.aiService,
    required this.gigRepository,
    required this.jsonResponseParser,
    required this.digestFileReader,
  });

  /// Extracts gigs from the digest path and saves them to the repository.
  TaskEither<Failure, Unit> call({required String digestPath}) {
    return digestFileReader
        .readMarkdownFiles(directory: '$digestPath/gigs')
        .flatMap(_extractAndSaveGigs);
  }

  TaskEither<Failure, Unit> _extractAndSaveGigs(
    List<DigestMarkdownFile> files,
  ) {
    return TaskEither.traverseListSeq<Failure, DigestMarkdownFile, Unit>(files, (
      file,
    ) {
      return _extractGigData(file.content, file.path).flatMap((data) {
        if (data == null) {
          return TaskEither.right(unit);
        }
        final gig = Gig(
          title: data['title'] as String? ?? 'Unknown',
          concern: data['concern'] != null
              ? Concern(name: data['concern'] as String)
              : null,
          location: data['location'] as String?,
          dates: data['dates'] as String?,
          achievements: (data['achievements'] as List<dynamic>?)
              ?.cast<String>(),
        );

        // Save to repository; a save failure does not stop the remaining files.
        return gigRepository
            .create(item: gig)
            .map((_) => unit)
            .orElse((_) => TaskEither.right(unit));
      });
    }).map((_) => unit);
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
}
