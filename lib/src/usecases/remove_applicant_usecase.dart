import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/applicant_repository.dart';

/// Use case for removing an applicant
class RemoveApplicantUseCase {
  /// The repository used to delete the applicant.
  final ApplicantRepository applicantRepository;

  /// Creates a new instance of [RemoveApplicantUseCase].
  RemoveApplicantUseCase({required this.applicantRepository});

  /// Remove the applicant identified by [applicantHandle].
  TaskEither<Failure, Unit> call({required String applicantHandle}) {
    return applicantRepository.deleteByHandle(handle: applicantHandle);
  }
}
