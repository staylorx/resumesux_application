import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/job_req_repository.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for updating an existing job requirement.
class UpdateJobReqUseCase {
  /// The repository used to update the job requirement.
  final JobReqRepository jobReqRepository;

  /// Creates a new instance of [UpdateJobReqUseCase].
  UpdateJobReqUseCase({required this.jobReqRepository});

  /// Updates the job requirement identified by [jobReqHandle] with [jobReq].
  TaskEither<Failure, JobReqWithHandle> call({
    required String jobReqHandle,
    required JobReq jobReq,
  }) {
    return jobReqRepository.update(
      item: JobReqWithHandle(
        handle: JobReqHandle(jobReqHandle),
        jobReq: jobReq,
      ),
    );
  }
}
