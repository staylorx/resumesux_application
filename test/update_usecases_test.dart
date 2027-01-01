// The update use cases take discrete business inputs on call() — the
// entity-qualified handle and the domain entity — never a handle-wrapped cargo
// object (bible §4.4, §1.5).

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockApplicantRepository extends Mock implements ApplicantRepository {}

class MockJobReqRepository extends Mock implements JobReqRepository {}

void main() {
  late MockApplicantRepository applicantRepository;
  late MockJobReqRepository jobReqRepository;
  late Applicant applicant;
  late JobReq jobReq;

  setUpAll(() {
    registerFallbackValue(
      ApplicantWithHandle(
        handle: const ApplicantHandle('fallback'),
        applicant: const Applicant(name: 'fallback', email: 'f@example.com'),
      ),
    );
    registerFallbackValue(
      JobReqWithHandle(
        handle: const JobReqHandle('fallback'),
        jobReq: JobReq(title: 'fallback', content: 'fallback'),
      ),
    );
  });

  setUp(() {
    applicantRepository = MockApplicantRepository();
    jobReqRepository = MockJobReqRepository();
    applicant = const Applicant(name: 'Ada', email: 'ada@example.com');
    jobReq = JobReq(title: 'Engineer', content: 'Job requirements body');
  });

  group('Given UpdateApplicantUseCase', () {
    group('When called with an applicantHandle and an applicant', () {
      test(
        'Then it passes the handle-wrapped applicant to the repository',
        () async {
          when(
            () => applicantRepository.update(item: any(named: 'item')),
          ).thenAnswer(
            (_) => TaskEither<Failure, ApplicantWithHandle>.right(
              ApplicantWithHandle(
                handle: const ApplicantHandle('app-1'),
                applicant: applicant,
              ),
            ),
          );

          final useCase = UpdateApplicantUseCase(
            applicantRepository: applicantRepository,
          );

          final result = await useCase(
            applicantHandle: 'app-1',
            applicant: applicant,
          ).run();

          final updated = result.getRight().toNullable();
          updated.should.not.beNull();
          updated!.handle.value.should.be('app-1');
          updated.applicant.should.be(applicant);

          final persisted =
              verify(
                    () => applicantRepository.update(
                      item: captureAny(named: 'item'),
                    ),
                  ).captured.single
                  as ApplicantWithHandle;
          persisted.handle.value.should.be('app-1');
          persisted.applicant.should.be(applicant);
        },
      );

      test('Then a repository failure travels as a Left value', () async {
        when(
          () => applicantRepository.update(item: any(named: 'item')),
        ).thenAnswer(
          (_) => TaskEither<Failure, ApplicantWithHandle>.left(
            const DatabaseWriteFailure('write failed'),
          ),
        );

        final useCase = UpdateApplicantUseCase(
          applicantRepository: applicantRepository,
        );

        final result = await useCase(
          applicantHandle: 'app-1',
          applicant: applicant,
        ).run();

        result.isLeft().should.beTrue();
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('write failed');
      });
    });
  });

  group('Given UpdateJobReqUseCase', () {
    group('When called with a jobReqHandle and a jobReq', () {
      test(
        'Then it passes the handle-wrapped job req to the repository',
        () async {
          when(
            () => jobReqRepository.update(item: any(named: 'item')),
          ).thenAnswer(
            (_) => TaskEither<Failure, JobReqWithHandle>.right(
              JobReqWithHandle(
                handle: const JobReqHandle('jr-1'),
                jobReq: jobReq,
              ),
            ),
          );

          final useCase = UpdateJobReqUseCase(
            jobReqRepository: jobReqRepository,
          );

          final result = await useCase(
            jobReqHandle: 'jr-1',
            jobReq: jobReq,
          ).run();

          final updated = result.getRight().toNullable();
          updated.should.not.beNull();
          updated!.handle.value.should.be('jr-1');
          updated.jobReq.should.be(jobReq);

          final persisted =
              verify(
                    () => jobReqRepository.update(
                      item: captureAny(named: 'item'),
                    ),
                  ).captured.single
                  as JobReqWithHandle;
          persisted.handle.value.should.be('jr-1');
          persisted.jobReq.should.be(jobReq);
        },
      );

      test('Then a repository failure travels as a Left value', () async {
        when(
          () => jobReqRepository.update(item: any(named: 'item')),
        ).thenAnswer(
          (_) => TaskEither<Failure, JobReqWithHandle>.left(
            const DatabaseWriteFailure('write failed'),
          ),
        );

        final useCase = UpdateJobReqUseCase(jobReqRepository: jobReqRepository);

        final result = await useCase(
          jobReqHandle: 'jr-1',
          jobReq: jobReq,
        ).run();

        result.isLeft().should.beTrue();
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('write failed');
      });
    });
  });
}
