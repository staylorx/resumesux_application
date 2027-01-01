import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/job_req_repository.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for retrieving job req from database
class GetJobReqUsecase {
  /// The repository used to retrieve the job requirement.
  final JobReqRepository repository;

  /// gets the instance of [GetJobReqUsecase].
  GetJobReqUsecase({required this.repository});

  /// Returns: [TaskEither<Failure, JobReqWithHandle>] containing the enriched job req or a failure.
  TaskEither<Failure, JobReqWithHandle> call({required String jobReqHandle}) {
    return repository.getByHandle(handle: jobReqHandle);
  }
}
