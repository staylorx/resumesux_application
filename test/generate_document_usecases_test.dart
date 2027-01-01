// The AI-generation use cases record the last AI response through an
// effectful flatMap step — never a side effect inside a pure `.map()`
// callback (bible §4.5: map transforms a value, flatMap sequences an effect).

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockAiService extends Mock implements AiService {}

class MockResumeRepository extends Mock implements ResumeRepository {}

class MockCoverLetterRepository extends Mock implements CoverLetterRepository {}

class MockFeedbackRepository extends Mock implements FeedbackRepository {}

class MockJobReqRepository extends Mock implements JobReqRepository {}

class MockGigRepository extends Mock implements GigRepository {}

class MockAssetRepository extends Mock implements AssetRepository {}

const _generated = '# Generated content';

void main() {
  late MockAiService aiService;
  late MockResumeRepository resumeRepository;
  late MockCoverLetterRepository coverLetterRepository;
  late MockFeedbackRepository feedbackRepository;
  late MockJobReqRepository jobReqRepository;
  late MockGigRepository gigRepository;
  late MockAssetRepository assetRepository;
  late Applicant applicant;
  late JobReq jobReq;
  late Resume resume;
  late CoverLetter coverLetter;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    aiService = MockAiService();
    resumeRepository = MockResumeRepository();
    coverLetterRepository = MockCoverLetterRepository();
    feedbackRepository = MockFeedbackRepository();
    jobReqRepository = MockJobReqRepository();
    gigRepository = MockGigRepository();
    assetRepository = MockAssetRepository();
    applicant = const Applicant(name: 'Ada', email: 'ada@example.com');
    jobReq = JobReq(title: 'Engineer', content: 'Job requirements body');
    resume = Resume(content: 'resume body');
    coverLetter = CoverLetter(content: 'cover body');
  });

  void stubAiSuccess() {
    when(
      () => aiService.generateContent(prompt: any(named: 'prompt')),
    ).thenAnswer((_) => TaskEither<Failure, String>.right(_generated));
  }

  void stubAiFailure() {
    when(
      () => aiService.generateContent(prompt: any(named: 'prompt')),
    ).thenAnswer(
      (_) => TaskEither<Failure, String>.left(const ServiceFailure('ai down')),
    );
  }

  group('Given GenerateResumeUseCase', () {
    test(
      'When the AI succeeds Then it returns the resume and records the last response',
      () async {
        stubAiSuccess();

        final result = await GenerateResumeUseCase(
          aiService: aiService,
          resumeRepository: resumeRepository,
        ).call(jobReq: jobReq, applicant: applicant, prompt: 'base').run();

        result.isRight().should.be(true);
        result.getRight().toNullable()!.content.should.be(_generated);
        final recorded = verify(
          () => resumeRepository.setLastAiResponse(captureAny()),
        ).captured;
        recorded.length.should.be(1);
        final response = recorded.single as Map<String, dynamic>;
        (response['content'] as String).should.be(_generated);
      },
    );

    test(
      'When the AI fails Then the failure travels as Left and the repository is untouched',
      () async {
        stubAiFailure();

        final result = await GenerateResumeUseCase(
          aiService: aiService,
          resumeRepository: resumeRepository,
        ).call(jobReq: jobReq, applicant: applicant, prompt: 'base').run();

        result.isLeft().should.be(true);
        result.getLeft().toNullable().should.be(
          const ServiceFailure('ai down'),
        );
        verifyNever(() => resumeRepository.setLastAiResponse(any()));
      },
    );

    test(
      'When call() is composed but not run Then the repository is untouched until run()',
      () async {
        stubAiSuccess();

        final task = GenerateResumeUseCase(
          aiService: aiService,
          resumeRepository: resumeRepository,
        ).call(jobReq: jobReq, applicant: applicant, prompt: 'base');

        verifyNever(() => resumeRepository.setLastAiResponse(any()));

        await task.run();

        verify(() => resumeRepository.setLastAiResponse(any())).called(1);
      },
    );
  });

  group('Given GenerateCoverLetterUseCase', () {
    test(
      'When the AI succeeds Then it returns the cover letter and records the last response',
      () async {
        stubAiSuccess();

        final result =
            await GenerateCoverLetterUseCase(
                  aiService: aiService,
                  coverLetterRepository: coverLetterRepository,
                )
                .call(
                  jobReq: jobReq,
                  resume: resume,
                  applicant: applicant,
                  prompt: 'base',
                )
                .run();

        result.isRight().should.be(true);
        result.getRight().toNullable()!.content.should.be(_generated);
        final recorded = verify(
          () => coverLetterRepository.setLastAiResponse(captureAny()),
        ).captured;
        recorded.length.should.be(1);
        final response = recorded.single as Map<String, dynamic>;
        (response['content'] as String).should.be(_generated);
      },
    );

    test(
      'When the AI fails Then the failure travels as Left and the repository is untouched',
      () async {
        stubAiFailure();

        final result =
            await GenerateCoverLetterUseCase(
                  aiService: aiService,
                  coverLetterRepository: coverLetterRepository,
                )
                .call(
                  jobReq: jobReq,
                  resume: resume,
                  applicant: applicant,
                  prompt: 'base',
                )
                .run();

        result.isLeft().should.be(true);
        result.getLeft().toNullable().should.be(
          const ServiceFailure('ai down'),
        );
        verifyNever(() => coverLetterRepository.setLastAiResponse(any()));
      },
    );
  });

  group('Given GenerateFeedbackUseCase', () {
    late GenerateFeedbackUseCase useCase;

    setUp(() {
      when(() => jobReqRepository.getLastAiResponseJson()).thenReturn(null);
      when(() => gigRepository.getLastAiResponsesJson()).thenReturn(null);
      when(() => assetRepository.getLastAiResponsesJson()).thenReturn(null);
      useCase = GenerateFeedbackUseCase(
        aiService: aiService,
        jobReqRepository: jobReqRepository,
        gigRepository: gigRepository,
        assetRepository: assetRepository,
        feedbackRepository: feedbackRepository,
      );
    });

    test(
      'When the AI succeeds Then it returns the feedback and records the last response',
      () async {
        stubAiSuccess();

        final result = await useCase
            .call(
              jobReq: jobReq,
              resume: resume,
              coverLetter: coverLetter,
              prompt: 'base',
              applicant: applicant,
            )
            .run();

        result.isRight().should.be(true);
        result.getRight().toNullable()!.content.should.be(_generated);
        final recorded = verify(
          () => feedbackRepository.setLastAiResponse(captureAny()),
        ).captured;
        recorded.length.should.be(1);
        final response = recorded.single as Map<String, dynamic>;
        (response['content'] as String).should.be(_generated);
      },
    );

    test(
      'When the AI fails Then the failure travels as Left and the repository is untouched',
      () async {
        stubAiFailure();

        final result = await useCase
            .call(
              jobReq: jobReq,
              resume: resume,
              coverLetter: coverLetter,
              prompt: 'base',
              applicant: applicant,
            )
            .run();

        result.isLeft().should.be(true);
        result.getLeft().toNullable().should.be(
          const ServiceFailure('ai down'),
        );
        verifyNever(() => feedbackRepository.setLastAiResponse(any()));
      },
    );
  });
}
