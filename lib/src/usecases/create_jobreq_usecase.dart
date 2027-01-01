import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/job_req_repository.dart';
import 'package:resumesux_application/src/services/handle_generator.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for creating a new job requirement in the repository.
class CreateJobReqUseCase {
  /// The repository used to persist the created job requirement.
  final JobReqRepository repository;

  /// Generates the handle for the new job requirement.
  final HandleGenerator handleGenerator;

  /// Creates a [CreateJobReqUseCase] with the given dependencies.
  CreateJobReqUseCase({
    required this.repository,
    required this.handleGenerator,
  });

  /// Creates a new job requirement from the given title and content and
  /// returns its generated handle.
  TaskEither<Failure, JobReqHandle> call({
    required String title,
    required String content,
    String? contentType,
  }) {
    final handle = handleGenerator.generateJobReqHandle();
    final jobReq = JobReq(
      title: title,
      content: content,
      contentType: contentType ?? 'text/markdown',
    );
    return repository.create(item: jobReq).map((_) => handle);
  }
}
