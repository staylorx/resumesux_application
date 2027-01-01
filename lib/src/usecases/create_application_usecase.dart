import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/business/application_repository.dart';
import 'package:resumesux_application/src/services/handle_generator.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for creating a new application.
class CreateApplicationUseCase {
  /// The repository used to persist the created application.
  final ApplicationRepository repository;

  /// Generates the handle for the new application.
  final HandleGenerator handleGenerator;

  /// Creates a [CreateApplicationUseCase] with the given dependencies.
  CreateApplicationUseCase({
    required this.repository,
    required this.handleGenerator,
  });

  /// Creates a new application from the given applicant, job requirement,
  /// resume, and optional cover letter and feedback, and returns its generated
  /// handle.
  TaskEither<Failure, ApplicationHandle> call({
    required Applicant applicant,
    required JobReq jobReq,
    required Resume resume,
    CoverLetter? coverLetter,
    Feedback? feedback,
  }) {
    final handle = handleGenerator.generateApplicationHandle();
    final newApplication = Application(
      applicant: applicant,
      jobReq: jobReq,
      resume: resume,
      coverLetter: coverLetter,
      feedback: feedback,
    );
    return repository.create(item: newApplication).map((_) => handle);
  }
}
