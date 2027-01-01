import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/job_req_repository.dart';

/// Use case for removing a job req
class RemoveJobReqUseCase {
  /// The repository used to delete the job requirement.
  final JobReqRepository jobReqRepository;

  /// Creates a new instance of [RemoveJobReqUseCase].
  RemoveJobReqUseCase({required this.jobReqRepository});

  /// Remove the job req identified by [jobReqHandle].
  TaskEither<Failure, Unit> call({required String jobReqHandle}) {
    return jobReqRepository.deleteByHandle(handle: jobReqHandle);
  }
}
