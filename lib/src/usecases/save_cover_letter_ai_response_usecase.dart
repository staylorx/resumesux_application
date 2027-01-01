import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/docs/cover_letter_repository.dart';

/// Use case for saving AI responses for cover letter to the database.
class SaveCoverLetterAiResponseUseCase {
  /// An optional repository used to read and save the cover letter AI response.
  final CoverLetterRepository? coverLetterRepository;

  /// Creates a new instance of [SaveCoverLetterAiResponseUseCase].
  SaveCoverLetterAiResponseUseCase({this.coverLetterRepository});

  /// Saves AI response for cover letter.
  ///
  /// Parameters:
  /// - [jobReqId]: The job requirement ID.
  ///
  /// Returns: [TaskEither<Failure, Unit>] indicating success or failure.
  TaskEither<Failure, Unit> call({required String jobReqId}) {
    final coverLetterAiResponseJson = coverLetterRepository
        ?.getLastAiResponseJson();
    if (coverLetterAiResponseJson != null && coverLetterRepository != null) {
      return coverLetterRepository!
          .saveAiResponse(
            aiResponseJson: coverLetterAiResponseJson,
            jobReqId: jobReqId,
            content: '', // Content is in the JSON
          )
          .orElse((_) => TaskEither.right(unit));
    }
    return TaskEither.right(unit);
  }
}
