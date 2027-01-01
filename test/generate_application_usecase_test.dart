// GenerateApplicationUseCase saves the six AI responses under the caller's
// job requirement handle — never an id derived from Object.hashCode, which is
// a VM int, unstable across runs/platforms and collision-prone (bible §1.5).

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockGenerateResumeUseCase extends Mock implements GenerateResumeUseCase {}

class MockGenerateCoverLetterUseCase extends Mock
    implements GenerateCoverLetterUseCase {}

class MockGenerateFeedbackUseCase extends Mock
    implements GenerateFeedbackUseCase {}

class MockSaveJobReqAiResponseUseCase extends Mock
    implements SaveJobReqAiResponseUseCase {}

class MockSaveGigAiResponseUseCase extends Mock
    implements SaveGigAiResponseUseCase {}

class MockSaveAssetAiResponseUseCase extends Mock
    implements SaveAssetAiResponseUseCase {}

class MockSaveResumeAiResponseUseCase extends Mock
    implements SaveResumeAiResponseUseCase {}

class MockSaveCoverLetterAiResponseUseCase extends Mock
    implements SaveCoverLetterAiResponseUseCase {}

class MockSaveFeedbackAiResponseUseCase extends Mock
    implements SaveFeedbackAiResponseUseCase {}

const _jobReqHandle = 'req-7';

void main() {
  late MockGenerateResumeUseCase generateResumeUseCase;
  late MockGenerateCoverLetterUseCase generateCoverLetterUseCase;
  late MockGenerateFeedbackUseCase generateFeedbackUseCase;
  late MockSaveJobReqAiResponseUseCase saveJobReqAiResponseUseCase;
  late MockSaveGigAiResponseUseCase saveGigAiResponseUseCase;
  late MockSaveAssetAiResponseUseCase saveAssetAiResponseUseCase;
  late MockSaveResumeAiResponseUseCase saveResumeAiResponseUseCase;
  late MockSaveCoverLetterAiResponseUseCase saveCoverLetterAiResponseUseCase;
  late MockSaveFeedbackAiResponseUseCase saveFeedbackAiResponseUseCase;
  late Applicant applicant;
  late JobReq jobReq;
  late Config config;
  late Resume resume;
  late CoverLetter coverLetter;
  late Feedback feedback;
  late List<String> progressMessages;
  late GenerateApplicationUseCase useCase;

  void stubSaves() {
    when(
      () => saveJobReqAiResponseUseCase.call(jobReqId: any(named: 'jobReqId')),
    ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));
    when(
      () => saveGigAiResponseUseCase.call(jobReqId: any(named: 'jobReqId')),
    ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));
    when(
      () => saveAssetAiResponseUseCase.call(jobReqId: any(named: 'jobReqId')),
    ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));
    when(
      () => saveResumeAiResponseUseCase.call(jobReqId: any(named: 'jobReqId')),
    ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));
    when(
      () => saveCoverLetterAiResponseUseCase.call(
        jobReqId: any(named: 'jobReqId'),
      ),
    ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));
    when(
      () =>
          saveFeedbackAiResponseUseCase.call(jobReqId: any(named: 'jobReqId')),
    ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));
  }

  setUpAll(() {
    registerFallbackValue(Resume(content: 'fallback'));
    registerFallbackValue(CoverLetter(content: 'fallback'));
    registerFallbackValue(Feedback(content: 'fallback'));
    registerFallbackValue(JobReq(title: 'fallback', content: 'fallback'));
    registerFallbackValue(const Applicant(name: 'fallback', email: 'f@x.com'));
  });

  setUp(() {
    generateResumeUseCase = MockGenerateResumeUseCase();
    generateCoverLetterUseCase = MockGenerateCoverLetterUseCase();
    generateFeedbackUseCase = MockGenerateFeedbackUseCase();
    saveJobReqAiResponseUseCase = MockSaveJobReqAiResponseUseCase();
    saveGigAiResponseUseCase = MockSaveGigAiResponseUseCase();
    saveAssetAiResponseUseCase = MockSaveAssetAiResponseUseCase();
    saveResumeAiResponseUseCase = MockSaveResumeAiResponseUseCase();
    saveCoverLetterAiResponseUseCase = MockSaveCoverLetterAiResponseUseCase();
    saveFeedbackAiResponseUseCase = MockSaveFeedbackAiResponseUseCase();
    applicant = const Applicant(name: 'Ada', email: 'ada@example.com');
    jobReq = JobReq(title: 'Engineer', content: 'Job requirements body');
    resume = Resume(content: 'resume body');
    coverLetter = CoverLetter(content: 'cover body');
    feedback = Feedback(content: 'feedback body');
    config = Config(
      outputDir: '/tmp/out',
      includeCover: true,
      includeFeedback: true,
      providers: const [],
      appendPrompt: false,
      applicant: applicant,
      digestPath: '/tmp/digest',
    );
    progressMessages = <String>[];
    useCase = GenerateApplicationUseCase(
      generateResumeUseCase: generateResumeUseCase,
      generateCoverLetterUseCase: generateCoverLetterUseCase,
      generateFeedbackUseCase: generateFeedbackUseCase,
      saveJobReqAiResponseUseCase: saveJobReqAiResponseUseCase,
      saveGigAiResponseUseCase: saveGigAiResponseUseCase,
      saveAssetAiResponseUseCase: saveAssetAiResponseUseCase,
      saveResumeAiResponseUseCase: saveResumeAiResponseUseCase,
      saveCoverLetterAiResponseUseCase: saveCoverLetterAiResponseUseCase,
      saveFeedbackAiResponseUseCase: saveFeedbackAiResponseUseCase,
    );
  });

  group('Given GenerateApplicationUseCase', () {
    group('When called with a jobReqHandle, cover letter and feedback', () {
      test(
        'Then every AI response save uses the passed jobReqHandle',
        () async {
          when(
            () => generateResumeUseCase(
              jobReq: any(named: 'jobReq'),
              applicant: any(named: 'applicant'),
              prompt: any(named: 'prompt'),
            ),
          ).thenAnswer((_) => TaskEither<Failure, Resume>.right(resume));
          when(
            () => generateCoverLetterUseCase(
              jobReq: any(named: 'jobReq'),
              resume: any(named: 'resume'),
              applicant: any(named: 'applicant'),
              prompt: any(named: 'prompt'),
            ),
          ).thenAnswer(
            (_) => TaskEither<Failure, CoverLetter>.right(coverLetter),
          );
          when(
            () => generateFeedbackUseCase(
              jobReq: any(named: 'jobReq'),
              resume: any(named: 'resume'),
              coverLetter: any(named: 'coverLetter'),
              prompt: any(named: 'prompt'),
              applicant: any(named: 'applicant'),
              tone: any(named: 'tone'),
              length: any(named: 'length'),
            ),
          ).thenAnswer((_) => TaskEither<Failure, Feedback>.right(feedback));
          stubSaves();

          final result = await useCase
              .call(
                jobReqHandle: _jobReqHandle,
                jobReq: jobReq,
                applicant: applicant,
                config: config,
                prompt: 'base prompt',
                includeCover: true,
                includeFeedback: true,
                progress: progressMessages.add,
              )
              .run();

          result.isRight().should.be(true);
          final application = result.getRight().toNullable()!;
          application.resume.should.be(resume);
          application.coverLetter!.should.be(coverLetter);
          application.feedback!.should.be(feedback);

          verify(
            () => saveJobReqAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);
          verify(
            () => saveGigAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);
          verify(
            () => saveAssetAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);
          verify(
            () => saveResumeAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);
          verify(
            () =>
                saveCoverLetterAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);
          verify(
            () => saveFeedbackAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);

          progressMessages
              .join('|')
              .should
              .be(
                'Starting application generation for job: Engineer|'
                'Generating resume|'
                'Resume generated successfully|'
                'Generating cover letter|'
                'Cover letter generated successfully|'
                'Generating feedback|'
                'Feedback generated successfully|'
                'Application generated successfully',
              );
        },
      );
    });

    group('When called without cover letter or feedback', () {
      test(
        'Then both generators are skipped and saves still use the handle',
        () async {
          when(
            () => generateResumeUseCase(
              jobReq: any(named: 'jobReq'),
              applicant: any(named: 'applicant'),
              prompt: any(named: 'prompt'),
            ),
          ).thenAnswer((_) => TaskEither<Failure, Resume>.right(resume));
          stubSaves();

          final result = await useCase
              .call(
                jobReqHandle: _jobReqHandle,
                jobReq: jobReq,
                applicant: applicant,
                config: config,
                prompt: 'base prompt',
                includeCover: false,
                includeFeedback: false,
                progress: progressMessages.add,
              )
              .run();

          result.isRight().should.be(true);
          final application = result.getRight().toNullable()!;
          application.coverLetter!.content.should.be('');
          application.feedback!.content.should.be('');

          verifyNever(
            () => generateCoverLetterUseCase(
              jobReq: any(named: 'jobReq'),
              resume: any(named: 'resume'),
              applicant: any(named: 'applicant'),
              prompt: any(named: 'prompt'),
            ),
          );
          verifyNever(
            () => generateFeedbackUseCase(
              jobReq: any(named: 'jobReq'),
              resume: any(named: 'resume'),
              coverLetter: any(named: 'coverLetter'),
              prompt: any(named: 'prompt'),
              applicant: any(named: 'applicant'),
              tone: any(named: 'tone'),
              length: any(named: 'length'),
            ),
          );
          verify(
            () => saveFeedbackAiResponseUseCase.call(jobReqId: _jobReqHandle),
          ).called(1);
        },
      );
    });

    group('When resume generation fails', () {
      test('Then the failure travels as a Left and no save runs', () async {
        when(
          () => generateResumeUseCase(
            jobReq: any(named: 'jobReq'),
            applicant: any(named: 'applicant'),
            prompt: any(named: 'prompt'),
          ),
        ).thenAnswer(
          (_) =>
              TaskEither<Failure, Resume>.left(const ServiceFailure('ai down')),
        );

        final result = await useCase
            .call(
              jobReqHandle: _jobReqHandle,
              jobReq: jobReq,
              applicant: applicant,
              config: config,
              prompt: 'base prompt',
              includeCover: true,
              includeFeedback: true,
              progress: progressMessages.add,
            )
            .run();

        result.isLeft().should.be(true);
        result.getLeft().toNullable().should.be(
          const ServiceFailure('ai down'),
        );
        verifyNever(
          () => saveJobReqAiResponseUseCase.call(
            jobReqId: any(named: 'jobReqId'),
          ),
        );
      });
    });

    group('When call() is composed but not run', () {
      test('Then no progress is reported until the chain runs', () async {
        when(
          () => generateResumeUseCase(
            jobReq: any(named: 'jobReq'),
            applicant: any(named: 'applicant'),
            prompt: any(named: 'prompt'),
          ),
        ).thenAnswer((_) => TaskEither<Failure, Resume>.right(resume));
        stubSaves();

        final task = useCase.call(
          jobReqHandle: _jobReqHandle,
          jobReq: jobReq,
          applicant: applicant,
          config: config,
          prompt: 'base prompt',
          includeCover: false,
          includeFeedback: false,
          progress: progressMessages.add,
        );

        progressMessages.should.beEmpty();

        await task.run();

        progressMessages
            .join('|')
            .should
            .be(
              'Starting application generation for job: Engineer|'
              'Generating resume|'
              'Resume generated successfully|'
              'Application generated successfully',
            );
      });
    });
  });
}
