import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/job_req_repository.dart';
import 'package:resumesux_application/src/repositories/file_repository.dart';
import 'package:resumesux_application/src/usecases/extract_jobreq_from_file_usecase.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for retrieving a job requirement, extracting it when the file is
/// not yet a parsed job requirement.
class GetJobReqUseCase {
  /// The repository used to retrieve job requirements.
  final JobReqRepository jobReqRepository;

  /// The use case used to extract a job requirement from the file when the
  /// file content is not a parseable job requirement.
  final ExtractJobReqFromFileUseCase createJobReqUseCase;

  /// The repository used to read job requirement files.
  final FileRepository fileRepository;

  /// Creates a new instance of [GetJobReqUseCase].
  GetJobReqUseCase({
    required this.jobReqRepository,
    required this.createJobReqUseCase,
    required this.fileRepository,
  });

  /// Retrieves the job requirement for the given path.
  ///
  /// Reads the file once and parses it with
  /// [JobReqRepository.createJobReqFromContent]. When that fails with a
  /// [ParsingFailure], falls back to [createJobReqUseCase], which extracts the
  /// job requirement from the file and persists it; its returned
  /// [JobReqWithHandle] is the result — the file is not re-read and the
  /// repository is not asked to create the job requirement a second time.
  ///
  /// Parameters:
  /// - [path]: Path to the job requirement file.
  ///
  /// Returns: [TaskEither<Failure, JobReqWithHandle>] the job requirement with handle or a failure.
  TaskEither<Failure, JobReqWithHandle> call({required String path}) {
    return TaskEither.fromEither(fileRepository.readFile(path: path)).flatMap((
      content,
    ) {
      return jobReqRepository
          .createJobReqFromContent(content: content, path: path)
          .orElse((failure) {
            if (failure is ParsingFailure) {
              return createJobReqUseCase(path: path);
            }
            return TaskEither.left(failure);
          });
    });
  }
}
