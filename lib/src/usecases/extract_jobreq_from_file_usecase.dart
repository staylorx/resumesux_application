import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/job_req_repository.dart';
import 'package:resumesux_application/src/repositories/file_repository.dart';
import 'package:resumesux_application/src/services/ai_service.dart';
import 'package:resumesux_application/src/services/json_response_parser.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for creating a new job requirement from a file.
class ExtractJobReqFromFileUseCase {
  /// The repository used to persist the created job requirement.
  final JobReqRepository jobReqRepository;

  /// The AI service used to extract job requirement data from file content.
  final AiService aiService;

  /// The repository used to read file contents.
  final FileRepository fileRepository;

  /// The parser used to read the JSON object out of the AI response.
  final JsonResponseParser jsonResponseParser;

  /// Creates a new instance of [ExtractJobReqFromFileUseCase].
  ExtractJobReqFromFileUseCase({
    required this.jobReqRepository,
    required this.aiService,
    required this.fileRepository,
    required this.jsonResponseParser,
  });

  /// Creates a new job requirement.
  ///
  /// Parameters:
  /// - [path]: Optional path to a job requirement file to extract data from.
  /// - [title]: The job title (required if path is not provided).
  /// - [content]: The job description content (required if path is not provided).
  /// - [salary]: Optional salary information.
  /// - [location]: Optional job location.
  /// - [concern]: Optional company concern.
  /// - [whereFound]: Optional source where the job was found.
  ///
  /// Returns: [TaskEither<Failure, JobReqWithHandle>] the created job requirement with handle or a failure.
  TaskEither<Failure, JobReqWithHandle> call({
    String? path,
    String? title,
    String? content,
    String? salary,
    String? location,
    Concern? concern,
    String? whereFound,
  }) {
    if (path != null) {
      return _extractJobReqData(path: path).flatMap((data) {
        final finalTitle = data['title'] as String? ?? 'Unknown';
        final finalContent = data['content'] as String? ?? '';
        final finalSalary = data['salary'] as String?;
        final finalLocation = data['location'] as String?;
        final finalConcern = data['concern'] != null
            ? Concern(name: data['concern'] as String)
            : null;
        final finalWhereFound = data['whereFound'] as String?;

        return _createJobReq(
          title: finalTitle,
          content: finalContent,
          salary: finalSalary ?? salary,
          location: finalLocation ?? location,
          concern: finalConcern ?? concern,
          whereFound: finalWhereFound ?? whereFound,
        );
      });
    } else {
      if ((title?.isEmpty ?? true) || (content?.isEmpty ?? true)) {
        return TaskEither.left(
          const ValidationFailure(
            'title and content are required when path is not provided',
          ),
        );
      }
      return _createJobReq(
        title: title!,
        content: content!,
        salary: salary,
        location: location,
        concern: concern,
        whereFound: whereFound,
      );
    }
  }

  TaskEither<Failure, Map<String, dynamic>> _extractJobReqData({
    required String path,
  }) {
    return fileRepository.readFile(path: path).toTaskEither().flatMap((
      content,
    ) {
      final prompt = _buildExtractionPrompt(content: content, path: path);
      return aiService.generateContent(prompt: prompt).flatMap((aiResponse) {
        return jsonResponseParser
            .parseObject(aiResponse)
            .mapLeft(
              (_) =>
                  const ParsingFailure('Failed to parse AI response as JSON'),
            )
            .toTaskEither();
      });
    });
  }

  TaskEither<Failure, JobReqWithHandle> _createJobReq({
    required String title,
    required String content,
    String? salary,
    String? location,
    Concern? concern,
    String? whereFound,
  }) {
    final createdDate = DateTime.now();
    final jobReq = JobReq(
      title: title,
      content: content,
      salary: salary,
      location: location,
      concern: concern,
      createdDate: createdDate,
      whereFound: whereFound,
    );
    return jobReqRepository.create(item: jobReq);
  }

  String _buildExtractionPrompt({
    required String content,
    required String path,
  }) {
    return '''
Please analyze the following job requirement content and extract the following information in JSON format:

- title: The job title
- salary: The salary information (if mentioned, otherwise null)
- location: The job location (if mentioned, otherwise null)
- concern: The company or organization name (if mentioned, otherwise null)

File path: $path
The file path may contain information about the concern (company), job title, location, etc. Use this to infer missing details if the content is ambiguous.

Return only valid JSON like:
{
  "title": "Software Engineer",
  "salary": "\$100,000 - \$120,000",
  "location": "San Francisco, CA",
  "concern": "Tech Company Inc."
}

Do your best, but if information is absolutely not present, use 'Unknown'. Make no assumptions beyond the content provided and the file path.


Job requirement content:
$content
''';
  }
}
