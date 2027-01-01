import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/usecases/generate_cover_letter_usecase.dart';
import 'package:resumesux_application/src/usecases/generate_feedback_usecase.dart';
import 'package:resumesux_application/src/usecases/generate_resume_usecase.dart';
import 'package:resumesux_application/src/usecases/save_asset_ai_response_usecase.dart';
import 'package:resumesux_application/src/usecases/save_cover_letter_ai_response_usecase.dart';
import 'package:resumesux_application/src/usecases/save_feedback_ai_response_usecase.dart';
import 'package:resumesux_application/src/usecases/save_gig_ai_response_usecase.dart';
import 'package:resumesux_application/src/usecases/save_job_req_ai_response_usecase.dart';
import 'package:resumesux_application/src/usecases/save_resume_ai_response_usecase.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for generating a complete job application including resume, cover letter, and feedback.
class GenerateApplicationUseCase {
  /// The use case that generates a resume for the application.
  final GenerateResumeUseCase generateResumeUseCase;

  /// The use case that generates a cover letter for the application.
  final GenerateCoverLetterUseCase generateCoverLetterUseCase;

  /// The use case that generates feedback for the application.
  final GenerateFeedbackUseCase generateFeedbackUseCase;

  /// Saves the job requirement AI response produced during generation.
  final SaveJobReqAiResponseUseCase saveJobReqAiResponseUseCase;

  /// Saves the gig AI response produced during generation.
  final SaveGigAiResponseUseCase saveGigAiResponseUseCase;

  /// Saves the asset AI response produced during generation.
  final SaveAssetAiResponseUseCase saveAssetAiResponseUseCase;

  /// Saves the resume AI response produced during generation.
  final SaveResumeAiResponseUseCase saveResumeAiResponseUseCase;

  /// Saves the cover letter AI response produced during generation.
  final SaveCoverLetterAiResponseUseCase saveCoverLetterAiResponseUseCase;

  /// Saves the feedback AI response produced during generation.
  final SaveFeedbackAiResponseUseCase saveFeedbackAiResponseUseCase;

  /// Creates a new instance of [GenerateApplicationUseCase].
  GenerateApplicationUseCase({
    required this.generateResumeUseCase,
    required this.generateCoverLetterUseCase,
    required this.generateFeedbackUseCase,
    required this.saveJobReqAiResponseUseCase,
    required this.saveGigAiResponseUseCase,
    required this.saveAssetAiResponseUseCase,
    required this.saveResumeAiResponseUseCase,
    required this.saveCoverLetterAiResponseUseCase,
    required this.saveFeedbackAiResponseUseCase,
  });

  /// Generates an application for the given job requirement.
  ///
  /// This method orchestrates the generation of a resume, optional cover letter,
  /// and optional feedback based on the provided parameters.
  ///
  /// Parameters:
  /// - [jobReqHandle]: The job requirement's business handle, saved as the key.
  /// - [jobReq]: The job requirement entity.
  /// - [applicant]: The applicant information.
  /// - [config]: The application configuration.
  /// - [prompt]: The prompt for AI generation.
  /// - [includeCover]: Whether to include a cover letter.
  /// - [includeFeedback]: Whether to include feedback.
  /// - [tone]: Tone parameter for feedback generation (0.0 = brutal, 1.0 = enthusiastic).
  /// - [length]: Length parameter for feedback generation (0.0 = brief, 1.0 = detailed).
  /// - [progress]: Callback function to report progress messages.
  ///
  /// Returns: [TaskEither<Failure, Application>] the generated application or a failure.
  TaskEither<Failure, Application> call({
    required String jobReqHandle,
    required JobReq jobReq,
    required Applicant applicant,
    required Config config,
    required String prompt,
    required bool includeCover,
    required bool includeFeedback,
    double tone = 0.5,
    double length = 0.5,
    required void Function(String) progress,
  }) {
    return TaskEither<Failure, Unit>.right(unit)
        .flatMap((_) {
          progress('Starting application generation for job: ${jobReq.title}');
          progress('Generating resume');
          return generateResumeUseCase(
            jobReq: jobReq,
            applicant: applicant,
            prompt: prompt,
          );
        })
        .flatMap((resume) {
          progress('Resume generated successfully');

          final coverLetterTask = includeCover
              ? TaskEither<Failure, Unit>.right(unit)
                    .flatMap((_) {
                      progress('Generating cover letter');
                      return generateCoverLetterUseCase(
                        jobReq: jobReq,
                        resume: resume,
                        applicant: applicant,
                        prompt: prompt,
                      );
                    })
                    .flatMap((coverLetter) {
                      progress('Cover letter generated successfully');
                      return TaskEither<Failure, CoverLetter>.right(
                        coverLetter,
                      );
                    })
              : TaskEither<Failure, CoverLetter>.right(
                  CoverLetter(content: ''),
                );

          return coverLetterTask.flatMap((coverLetter) {
            final feedbackTask = includeFeedback
                ? TaskEither<Failure, Unit>.right(unit)
                      .flatMap((_) {
                        progress('Generating feedback');
                        return generateFeedbackUseCase(
                          jobReq: jobReq,
                          resume: resume,
                          coverLetter: coverLetter,
                          prompt: prompt,
                          applicant: applicant,
                          tone: tone,
                          length: length,
                        );
                      })
                      .flatMap((feedback) {
                        progress('Feedback generated successfully');
                        return TaskEither<Failure, Feedback>.right(feedback);
                      })
                : TaskEither<Failure, Feedback>.right(Feedback(content: ''));

            return feedbackTask.flatMap((feedback) {
              final application = Application(
                applicant: applicant,
                jobReq: jobReq,
                resume: resume,
                coverLetter: coverLetter,
                feedback: feedback,
              );

              return saveJobReqAiResponseUseCase
                  .call(jobReqId: jobReqHandle)
                  .flatMap(
                    (_) =>
                        saveGigAiResponseUseCase.call(jobReqId: jobReqHandle),
                  )
                  .flatMap(
                    (_) =>
                        saveAssetAiResponseUseCase.call(jobReqId: jobReqHandle),
                  )
                  .flatMap(
                    (_) => saveResumeAiResponseUseCase.call(
                      jobReqId: jobReqHandle,
                    ),
                  )
                  .flatMap(
                    (_) => saveCoverLetterAiResponseUseCase.call(
                      jobReqId: jobReqHandle,
                    ),
                  )
                  .flatMap(
                    (_) => saveFeedbackAiResponseUseCase.call(
                      jobReqId: jobReqHandle,
                    ),
                  )
                  .flatMap((_) {
                    progress('Application generated successfully');
                    return TaskEither<Failure, Application>.right(application);
                  });
            });
          });
        });
  }
}
