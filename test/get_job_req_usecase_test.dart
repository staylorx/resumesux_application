// GetJobReqUseCase reads the job-requirement file once: when parsing fails it
// hands off to ExtractJobReqFromFileUseCase and returns that use case's
// JobReqWithHandle, rather than discarding the value and re-reading the file
// to create the job requirement a second time.

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockJobReqRepository extends Mock implements JobReqRepository {}

class MockFileRepository extends Mock implements FileRepository {}

class MockExtractJobReqFromFileUseCase extends Mock
    implements ExtractJobReqFromFileUseCase {}

const _path = 'jobs/TechInnovate/Software Engineer/job_req.md';
const _rawContent = 'Raw job posting text';
const _parsedHandle = JobReqHandle('jobreq-parsed');
const _extractedHandle = JobReqHandle('jobreq-extracted');

void main() {
  late MockJobReqRepository jobReqRepository;
  late MockFileRepository fileRepository;
  late MockExtractJobReqFromFileUseCase extractUseCase;
  late GetJobReqUseCase useCase;
  late JobReqWithHandle parsedResult;
  late JobReqWithHandle extractedResult;

  setUpAll(() {
    registerFallbackValue(JobReq(title: 'fallback', content: 'fallback'));
  });

  setUp(() {
    jobReqRepository = MockJobReqRepository();
    fileRepository = MockFileRepository();
    extractUseCase = MockExtractJobReqFromFileUseCase();
    useCase = GetJobReqUseCase(
      jobReqRepository: jobReqRepository,
      createJobReqUseCase: extractUseCase,
      fileRepository: fileRepository,
    );
    parsedResult = JobReqWithHandle(
      handle: _parsedHandle,
      jobReq: JobReq(title: 'Parsed', content: 'Parsed body'),
    );
    extractedResult = JobReqWithHandle(
      handle: _extractedHandle,
      jobReq: JobReq(title: 'Extracted', content: 'Extracted body'),
    );

    when(
      () => fileRepository.readFile(path: any(named: 'path')),
    ).thenReturn(const Right<Failure, String>(_rawContent));
  });

  void stubParsedSuccess() {
    when(
      () => jobReqRepository.createJobReqFromContent(
        content: any(named: 'content'),
        path: any(named: 'path'),
      ),
    ).thenAnswer(
      (_) => TaskEither<Failure, JobReqWithHandle>.right(parsedResult),
    );
  }

  void stubParsingFailure() {
    when(
      () => jobReqRepository.createJobReqFromContent(
        content: any(named: 'content'),
        path: any(named: 'path'),
      ),
    ).thenAnswer(
      (_) => TaskEither<Failure, JobReqWithHandle>.left(
        const ParsingFailure('not a job requirement file'),
      ),
    );
  }

  group('Given GetJobReqUseCase', () {
    test(
      'When the file parses Then it returns the parsed JobReqWithHandle without invoking the extractor',
      () async {
        stubParsedSuccess();

        final result = await useCase(path: _path).run();

        result.isRight().should.be(true);
        result.getRight().toNullable()!.should.be(parsedResult);
        verifyNever(() => extractUseCase(path: any(named: 'path')));
        verify(() => fileRepository.readFile(path: _path)).called(1);
      },
    );

    test(
      'When parsing fails Then it returns the extractor value, reads the file once and never creates from content twice',
      () async {
        stubParsingFailure();
        when(() => extractUseCase(path: any(named: 'path'))).thenAnswer(
          (_) => TaskEither<Failure, JobReqWithHandle>.right(extractedResult),
        );

        final result = await useCase(path: _path).run();

        result.isRight().should.be(true);
        result.getRight().toNullable()!.should.be(extractedResult);
        result.getRight().toNullable()!.handle.should.be(_extractedHandle);
        verify(() => fileRepository.readFile(path: _path)).called(1);
        verify(
          () => jobReqRepository.createJobReqFromContent(
            content: _rawContent,
            path: _path,
          ),
        ).called(1);
        verify(() => extractUseCase(path: _path)).called(1);
      },
    );

    test(
      'When parsing fails with a non-parsing failure Then the failure travels as Left and the extractor is untouched',
      () async {
        when(
          () => jobReqRepository.createJobReqFromContent(
            content: any(named: 'content'),
            path: any(named: 'path'),
          ),
        ).thenAnswer(
          (_) => TaskEither<Failure, JobReqWithHandle>.left(
            const DatabaseFailure('db down'),
          ),
        );

        final result = await useCase(path: _path).run();

        result.isLeft().should.be(true);
        result.getLeft().toNullable().should.be(
          const DatabaseFailure('db down'),
        );
        verifyNever(() => extractUseCase(path: any(named: 'path')));
      },
    );

    test(
      'When the file cannot be read Then the failure travels as Left and nothing else runs',
      () async {
        when(
          () => fileRepository.readFile(path: any(named: 'path')),
        ).thenReturn(
          const Left<Failure, String>(NotFoundFailure('missing file')),
        );

        final result = await useCase(path: _path).run();

        result.isLeft().should.be(true);
        result.getLeft().toNullable().should.be(
          const NotFoundFailure('missing file'),
        );
        verifyNever(
          () => jobReqRepository.createJobReqFromContent(
            content: any(named: 'content'),
            path: any(named: 'path'),
          ),
        );
        verifyNever(() => extractUseCase(path: any(named: 'path')));
      },
    );

    test(
      'When call() is composed but not run Then the repository is untouched until run()',
      () async {
        stubParsedSuccess();

        final task = useCase(path: _path);

        verifyNever(
          () => jobReqRepository.createJobReqFromContent(
            content: any(named: 'content'),
            path: any(named: 'path'),
          ),
        );

        await task.run();

        verify(
          () => jobReqRepository.createJobReqFromContent(
            content: _rawContent,
            path: _path,
          ),
        ).called(1);
      },
    );
  });
}
