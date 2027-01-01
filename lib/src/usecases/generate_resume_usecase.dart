import 'package:fpdart/fpdart.dart';
import 'package:resumesux_application/src/failure.dart';
import 'package:resumesux_application/src/repositories/docs/resume_repository.dart';
import 'package:resumesux_application/src/services/ai_service.dart';
import 'package:resumesux_domain/resumesux_domain.dart';

/// Use case for generating a resume.
class GenerateResumeUseCase {
  /// The AI service used to generate the resume content.
  final AiService aiService;

  /// An optional repository used to persist the last AI response.
  final ResumeRepository? resumeRepository;

  /// Creates a new instance of [GenerateResumeUseCase].
  GenerateResumeUseCase({required this.aiService, this.resumeRepository});

  /// Generates a resume for the given job requirement and applicant.
  ///
  /// Parameters:
  /// - [jobReq]: The job requirement.
  /// - [applicant]: The applicant information.
  /// - [prompt]: The base prompt for AI generation.
  ///
  /// Returns: [TaskEither<Failure, Resume>] the generated resume or a failure.
  TaskEither<Failure, Resume> call({
    required JobReq jobReq,
    required Applicant applicant,
    required String prompt,
  }) {
    final gigsContent = applicant.gigs
        .map(
          (gig) =>
              '${gig.concern?.name} - ${gig.title}\n${gig.achievements?.join('\n') ?? ''}',
        )
        .toList();
    final assetsContent = applicant.assets
        .map((asset) => asset.content)
        .toList();

    final fullPrompt = _buildResumePrompt(
      jobReq: jobReq.content,
      gigs: gigsContent,
      assets: assetsContent,
      customPrompt: prompt,
      applicant: applicant,
    );

    return aiService.generateContent(prompt: fullPrompt).flatMap((content) {
      resumeRepository?.setLastAiResponse({'content': content});
      return TaskEither<Failure, Resume>.right(Resume(content: content));
    });
  }

  String _buildResumePrompt({
    required String jobReq,
    required List<String> gigs,
    required List<String> assets,
    required String customPrompt,
    required Applicant applicant,
  }) {
    final header = _buildApplicantHeader(applicant: applicant);
    return '''
$header

Generate an ATS-optimized resume. $customPrompt

Job Requirements:
$jobReq'

Work Experiences:
${gigs.map((g) => '---\n$g').join('\n')}

Qualifications:
${assets.map((a) => '---\n$a').join('\n')}

Please generate a resume in markdown format optimized for ATS systems.
Do not hallucinate any information. Use only the provided data.
Include all provided work experiences and qualifications. Do not add any skills, experiences, or qualifications not explicitly provided in the Work Experiences and Qualifications sections. If the provided data does not match the job requirements, still use only the provided data without modification or addition. Limit the resume to 1-2 pages. Quantify achievements where possible.
Output only the plain markdown content without any code blocks, backticks, or additional explanatory text.
''';
  }

  String _buildApplicantHeader({required Applicant applicant}) {
    final address = applicant.address;
    return '''
Applicant Information:
Name: ${applicant.name}
Preferred Name: ${applicant.preferredName}
Email: ${applicant.email}
Phone: ${applicant.phone}
${address != null ? 'Address: ${address.street1}${address.street2 != null ? ', ${address.street2}' : ''}, ${address.city}, ${address.state} ${address.zip}' : ''}
LinkedIn: ${applicant.linkedin}
GitHub: ${applicant.github}
Portfolio: ${applicant.portfolio}
''';
  }
}
