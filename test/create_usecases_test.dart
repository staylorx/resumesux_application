// The create use cases take their dependencies at construction and their
// business inputs on call() (bible §4.4: business params, never cargo bound at
// construction).

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:resumesux_application/src/usecases/create_application_usecase.dart';
import 'package:resumesux_application/src/usecases/create_jobreq_usecase.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockApplicationRepository extends Mock implements ApplicationRepository {}

class MockJobReqRepository extends Mock implements JobReqRepository {}

class MockHandleGenerator extends Mock implements HandleGenerator {}

void main() {
  late MockApplicationRepository applicationRepository;
  late MockJobReqRepository jobReqRepository;
  late MockHandleGenerator handleGenerator;
  late Applicant applicant;
  late JobReq jobReq;
  late Resume resume;
  late CoverLetter coverLetter;
  late Feedback feedback;

  setUpAll(() {
    registerFallbackValue(
      Application(
        applicant: const Applicant(name: 'fallback', email: 'f@example.com'),
        jobReq: JobReq(title: 'fallback', content: 'fallback'),
        resume: Resume(content: 'fallback'),
      ),
    );
    registerFallbackValue(JobReq(title: 'fallback', content: 'fallback'));
  });

  setUp(() {
    applicationRepository = MockApplicationRepository();
    jobReqRepository = MockJobReqRepository();
    handleGenerator = MockHandleGenerator();
    applicant = const Applicant(name: 'Ada', email: 'ada@example.com');
    jobReq = JobReq(title: 'Engineer', content: 'Job requirements body');
    resume = Resume(content: 'Resume body');
    coverLetter = CoverLetter(content: 'Cover letter body');
    feedback = Feedback(content: 'Feedback body');
  });

  group('Given CreateApplicationUseCase', () {
    group('When called with the application entities', () {
      test('Then it persists them and answers the generated handle', () async {
        when(
          handleGenerator.generateApplicationHandle,
        ).thenReturn(const ApplicationHandle('app-1'));
        when(
          () => applicationRepository.create(item: any(named: 'item')),
        ).thenAnswer(
          (_) => TaskEither<Failure, ApplicationWithHandle>.right(
            ApplicationWithHandle(
              handle: const ApplicationHandle('app-1'),
              application: Application(
                applicant: applicant,
                jobReq: jobReq,
                resume: resume,
              ),
            ),
          ),
        );

        final useCase = CreateApplicationUseCase(
          repository: applicationRepository,
          handleGenerator: handleGenerator,
        );

        final result = await useCase(
          applicant: applicant,
          jobReq: jobReq,
          resume: resume,
          coverLetter: coverLetter,
          feedback: feedback,
        ).run();

        result.getRight().toNullable()?.value.should.be('app-1');
        final created =
            verify(
                  () => applicationRepository.create(
                    item: captureAny(named: 'item'),
                  ),
                ).captured.single
                as Application;
        created.applicant.should.be(applicant);
        created.jobReq.should.be(jobReq);
        created.resume.should.be(resume);
        created.coverLetter.should.be(coverLetter);
        created.feedback.should.be(feedback);
      });

      test('Then a repository failure travels as a Left value', () async {
        when(
          handleGenerator.generateApplicationHandle,
        ).thenReturn(const ApplicationHandle('app-1'));
        when(
          () => applicationRepository.create(item: any(named: 'item')),
        ).thenAnswer(
          (_) => TaskEither<Failure, ApplicationWithHandle>.left(
            const DatabaseWriteFailure('write failed'),
          ),
        );

        final useCase = CreateApplicationUseCase(
          repository: applicationRepository,
          handleGenerator: handleGenerator,
        );

        final result = await useCase(
          applicant: applicant,
          jobReq: jobReq,
          resume: resume,
        ).run();

        result.isLeft().should.beTrue();
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('write failed');
      });
    });
  });

  group('Given CreateJobReqUseCase', () {
    group('When called with a title and content', () {
      test(
        'Then it persists a JobReq and answers the generated handle',
        () async {
          when(
            handleGenerator.generateJobReqHandle,
          ).thenReturn(const JobReqHandle('jr-1'));
          when(
            () => jobReqRepository.create(item: any(named: 'item')),
          ).thenAnswer(
            (_) => TaskEither<Failure, JobReqWithHandle>.right(
              JobReqWithHandle(
                handle: const JobReqHandle('jr-1'),
                jobReq: JobReq(title: 'Engineer', content: 'Body'),
              ),
            ),
          );

          final useCase = CreateJobReqUseCase(
            repository: jobReqRepository,
            handleGenerator: handleGenerator,
          );

          final result = await useCase(
            title: 'Engineer',
            content: 'Body',
          ).run();

          result.getRight().toNullable()?.value.should.be('jr-1');
          final created =
              verify(
                    () => jobReqRepository.create(
                      item: captureAny(named: 'item'),
                    ),
                  ).captured.single
                  as JobReq;
          created.title.should.be('Engineer');
          created.content.should.be('Body');
          created.contentType.should.be('text/markdown');
        },
      );

      test('Then a repository failure travels as a Left value', () async {
        when(
          handleGenerator.generateJobReqHandle,
        ).thenReturn(const JobReqHandle('jr-1'));
        when(
          () => jobReqRepository.create(item: any(named: 'item')),
        ).thenAnswer(
          (_) => TaskEither<Failure, JobReqWithHandle>.left(
            const DatabaseWriteFailure('write failed'),
          ),
        );

        final useCase = CreateJobReqUseCase(
          repository: jobReqRepository,
          handleGenerator: handleGenerator,
        );

        final result = await useCase(title: 'Engineer', content: 'Body').run();

        result.isLeft().should.beTrue();
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('write failed');
      });
    });
  });
}
