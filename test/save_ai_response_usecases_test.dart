// The six Save*AiResponseUseCase paths propagate a repository failure as a
// Left value — never swallow it via `.orElse((_) => TaskEither.right(unit))`
// (bible §4.6/§4.9: failures travel as typed values to the caller).

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockAssetRepository extends Mock implements AssetRepository {}

class MockGigRepository extends Mock implements GigRepository {}

class MockJobReqRepository extends Mock implements JobReqRepository {}

class MockCoverLetterRepository extends Mock implements CoverLetterRepository {}

class MockFeedbackRepository extends Mock implements FeedbackRepository {}

class MockResumeRepository extends Mock implements ResumeRepository {}

const _json = '{"content":"generated"}';
const _jobReqId = 'req-1';

void main() {
  late MockAssetRepository assetRepository;
  late MockGigRepository gigRepository;
  late MockJobReqRepository jobReqRepository;
  late MockCoverLetterRepository coverLetterRepository;
  late MockFeedbackRepository feedbackRepository;
  late MockResumeRepository resumeRepository;

  setUp(() {
    assetRepository = MockAssetRepository();
    gigRepository = MockGigRepository();
    jobReqRepository = MockJobReqRepository();
    coverLetterRepository = MockCoverLetterRepository();
    feedbackRepository = MockFeedbackRepository();
    resumeRepository = MockResumeRepository();
  });

  group('Given SaveAssetAiResponseUseCase', () {
    test('When a response exists Then it saves it and answers Right', () async {
      when(() => assetRepository.getLastAiResponsesJson()).thenReturn(_json);
      when(
        () => assetRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
        ),
      ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));

      final result = await SaveAssetAiResponseUseCase(
        assetRepository: assetRepository,
      ).call(jobReqId: _jobReqId).run();

      result.isRight().should.be(true);
      verify(
        () => assetRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
        ),
      ).called(1);
    });

    test(
      'When the repository fails Then the failure travels as Left',
      () async {
        when(() => assetRepository.getLastAiResponsesJson()).thenReturn(_json);
        when(
          () => assetRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, Unit>.left(
            const DatabaseWriteFailure('save failed'),
          ),
        );

        final result = await SaveAssetAiResponseUseCase(
          assetRepository: assetRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isLeft().should.be(true);
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('save failed');
      },
    );

    test(
      'When no response exists Then it does not save and answers Right',
      () async {
        when(() => assetRepository.getLastAiResponsesJson()).thenReturn(null);

        final result = await SaveAssetAiResponseUseCase(
          assetRepository: assetRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isRight().should.be(true);
        verifyNever(
          () => assetRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
          ),
        );
      },
    );
  });

  group('Given SaveGigAiResponseUseCase', () {
    test('When a response exists Then it saves it and answers Right', () async {
      when(() => gigRepository.getLastAiResponsesJson()).thenReturn(_json);
      when(
        () => gigRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
        ),
      ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));

      final result = await SaveGigAiResponseUseCase(
        gigRepository: gigRepository,
      ).call(jobReqId: _jobReqId).run();

      result.isRight().should.be(true);
      verify(
        () => gigRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
        ),
      ).called(1);
    });

    test(
      'When the repository fails Then the failure travels as Left',
      () async {
        when(() => gigRepository.getLastAiResponsesJson()).thenReturn(_json);
        when(
          () => gigRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, Unit>.left(
            const DatabaseWriteFailure('save failed'),
          ),
        );

        final result = await SaveGigAiResponseUseCase(
          gigRepository: gigRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isLeft().should.be(true);
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('save failed');
      },
    );

    test(
      'When no response exists Then it does not save and answers Right',
      () async {
        when(() => gigRepository.getLastAiResponsesJson()).thenReturn(null);

        final result = await SaveGigAiResponseUseCase(
          gigRepository: gigRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isRight().should.be(true);
        verifyNever(
          () => gigRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
          ),
        );
      },
    );
  });

  group('Given SaveJobReqAiResponseUseCase', () {
    test('When a response exists Then it saves it and answers Right', () async {
      when(() => jobReqRepository.getLastAiResponseJson()).thenReturn(_json);
      when(
        () => jobReqRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
        ),
      ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));

      final result = await SaveJobReqAiResponseUseCase(
        jobReqRepository: jobReqRepository,
      ).call(jobReqId: _jobReqId).run();

      result.isRight().should.be(true);
      verify(
        () => jobReqRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
        ),
      ).called(1);
    });

    test(
      'When the repository fails Then the failure travels as Left',
      () async {
        when(() => jobReqRepository.getLastAiResponseJson()).thenReturn(_json);
        when(
          () => jobReqRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, Unit>.left(
            const DatabaseWriteFailure('save failed'),
          ),
        );

        final result = await SaveJobReqAiResponseUseCase(
          jobReqRepository: jobReqRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isLeft().should.be(true);
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('save failed');
      },
    );

    test(
      'When no response exists Then it does not save and answers Right',
      () async {
        when(() => jobReqRepository.getLastAiResponseJson()).thenReturn(null);

        final result = await SaveJobReqAiResponseUseCase(
          jobReqRepository: jobReqRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isRight().should.be(true);
        verifyNever(
          () => jobReqRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
          ),
        );
      },
    );
  });

  group('Given SaveCoverLetterAiResponseUseCase', () {
    test('When a response exists Then it saves it and answers Right', () async {
      when(
        () => coverLetterRepository.getLastAiResponseJson(),
      ).thenReturn(_json);
      when(
        () => coverLetterRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
          content: '',
        ),
      ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));

      final result = await SaveCoverLetterAiResponseUseCase(
        coverLetterRepository: coverLetterRepository,
      ).call(jobReqId: _jobReqId).run();

      result.isRight().should.be(true);
      verify(
        () => coverLetterRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
          content: '',
        ),
      ).called(1);
    });

    test(
      'When the repository fails Then the failure travels as Left',
      () async {
        when(
          () => coverLetterRepository.getLastAiResponseJson(),
        ).thenReturn(_json);
        when(
          () => coverLetterRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
            content: '',
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, Unit>.left(
            const DatabaseWriteFailure('save failed'),
          ),
        );

        final result = await SaveCoverLetterAiResponseUseCase(
          coverLetterRepository: coverLetterRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isLeft().should.be(true);
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('save failed');
      },
    );

    test(
      'When no response exists Then it does not save and answers Right',
      () async {
        when(
          () => coverLetterRepository.getLastAiResponseJson(),
        ).thenReturn(null);

        final result = await SaveCoverLetterAiResponseUseCase(
          coverLetterRepository: coverLetterRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isRight().should.be(true);
        verifyNever(
          () => coverLetterRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
            content: '',
          ),
        );
      },
    );

    test('When the repository is null Then it answers Right', () async {
      final result = await SaveCoverLetterAiResponseUseCase()
          .call(jobReqId: _jobReqId)
          .run();

      result.isRight().should.be(true);
    });
  });

  group('Given SaveFeedbackAiResponseUseCase', () {
    test('When a response exists Then it saves it and answers Right', () async {
      when(() => feedbackRepository.getLastAiResponseJson()).thenReturn(_json);
      when(
        () => feedbackRepository.saveAiResponse(
          aiResponseJson: _json,
          content: '',
          jobReqId: _jobReqId,
        ),
      ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));

      final result = await SaveFeedbackAiResponseUseCase(
        feedbackRepository: feedbackRepository,
      ).call(jobReqId: _jobReqId).run();

      result.isRight().should.be(true);
      verify(
        () => feedbackRepository.saveAiResponse(
          aiResponseJson: _json,
          content: '',
          jobReqId: _jobReqId,
        ),
      ).called(1);
    });

    test(
      'When the repository fails Then the failure travels as Left',
      () async {
        when(
          () => feedbackRepository.getLastAiResponseJson(),
        ).thenReturn(_json);
        when(
          () => feedbackRepository.saveAiResponse(
            aiResponseJson: _json,
            content: '',
            jobReqId: _jobReqId,
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, Unit>.left(
            const DatabaseWriteFailure('save failed'),
          ),
        );

        final result = await SaveFeedbackAiResponseUseCase(
          feedbackRepository: feedbackRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isLeft().should.be(true);
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('save failed');
      },
    );

    test(
      'When no response exists Then it does not save and answers Right',
      () async {
        when(() => feedbackRepository.getLastAiResponseJson()).thenReturn(null);

        final result = await SaveFeedbackAiResponseUseCase(
          feedbackRepository: feedbackRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isRight().should.be(true);
        verifyNever(
          () => feedbackRepository.saveAiResponse(
            aiResponseJson: _json,
            content: '',
            jobReqId: _jobReqId,
          ),
        );
      },
    );

    test('When the repository is null Then it answers Right', () async {
      final result = await SaveFeedbackAiResponseUseCase()
          .call(jobReqId: _jobReqId)
          .run();

      result.isRight().should.be(true);
    });
  });

  group('Given SaveResumeAiResponseUseCase', () {
    test('When a response exists Then it saves it and answers Right', () async {
      when(() => resumeRepository.getLastAiResponseJson()).thenReturn(_json);
      when(
        () => resumeRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
          content: '',
        ),
      ).thenAnswer((_) => TaskEither<Failure, Unit>.right(unit));

      final result = await SaveResumeAiResponseUseCase(
        resumeRepository: resumeRepository,
      ).call(jobReqId: _jobReqId).run();

      result.isRight().should.be(true);
      verify(
        () => resumeRepository.saveAiResponse(
          aiResponseJson: _json,
          jobReqId: _jobReqId,
          content: '',
        ),
      ).called(1);
    });

    test(
      'When the repository fails Then the failure travels as Left',
      () async {
        when(() => resumeRepository.getLastAiResponseJson()).thenReturn(_json);
        when(
          () => resumeRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
            content: '',
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, Unit>.left(
            const DatabaseWriteFailure('save failed'),
          ),
        );

        final result = await SaveResumeAiResponseUseCase(
          resumeRepository: resumeRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isLeft().should.be(true);
        result
            .fold((failure) => failure.message, (_) => '')
            .should
            .be('save failed');
      },
    );

    test(
      'When no response exists Then it does not save and answers Right',
      () async {
        when(() => resumeRepository.getLastAiResponseJson()).thenReturn(null);

        final result = await SaveResumeAiResponseUseCase(
          resumeRepository: resumeRepository,
        ).call(jobReqId: _jobReqId).run();

        result.isRight().should.be(true);
        verifyNever(
          () => resumeRepository.saveAiResponse(
            aiResponseJson: _json,
            jobReqId: _jobReqId,
            content: '',
          ),
        );
      },
    );

    test('When the repository is null Then it answers Right', () async {
      final result = await SaveResumeAiResponseUseCase()
          .call(jobReqId: _jobReqId)
          .run();

      result.isRight().should.be(true);
    });
  });
}
