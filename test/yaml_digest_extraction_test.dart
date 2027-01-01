// The yaml_digest extraction use cases read their files through the
// DigestFileReader port, so the throwing `dart:io` calls and their conversion
// to Failure values stay at the adapter boundary (bible §4.5, §4.8).

import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resumesux_application/resumesux_application.dart';
import 'package:resumesux_application/src/infrastructure/digest_file_reader_impl.dart';
import 'package:resumesux_application/src/infrastructure/json_response_parser_impl.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

class MockAiService extends Mock implements AiService {}

class MockGigRepository extends Mock implements GigRepository {}

class MockAssetRepository extends Mock implements AssetRepository {}

class MockApplicantRepository extends Mock implements ApplicantRepository {}

class MockHandleGenerator extends Mock implements HandleGenerator {}

void main() {
  late Directory root;
  late MockAiService aiService;
  late MockGigRepository gigRepository;
  late MockAssetRepository assetRepository;
  late MockApplicantRepository applicantRepository;
  late MockHandleGenerator handleGenerator;

  setUp(() {
    root = Directory.systemTemp.createTempSync('rsx_digest_');
    aiService = MockAiService();
    gigRepository = MockGigRepository();
    assetRepository = MockAssetRepository();
    applicantRepository = MockApplicantRepository();
    handleGenerator = MockHandleGenerator();
    registerFallbackValue(const Gig(title: 'fallback'));
    registerFallbackValue(Asset(content: 'fallback'));
    registerFallbackValue(
      const Applicant(name: 'fallback', email: 'fallback@example.com'),
    );
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  void write(String relativePath, String content) {
    final file = File(
      '${root.path}${Platform.pathSeparator}'
      '${relativePath.replaceAll('/', Platform.pathSeparator)}',
    );
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  ExtractGigsFromDigestUseCase gigsUseCase() => ExtractGigsFromDigestUseCase(
    aiService: aiService,
    gigRepository: gigRepository,
    jsonResponseParser: const JsonResponseParserImpl(),
    digestFileReader: const DigestFileReaderImpl(),
  );

  ExtractAssetsFromDigestUseCase assetsUseCase() =>
      ExtractAssetsFromDigestUseCase(
        aiService: aiService,
        assetRepository: assetRepository,
        jsonResponseParser: const JsonResponseParserImpl(),
        digestFileReader: const DigestFileReaderImpl(),
      );

  ExtractApplicantFromDigestUseCase applicantUseCase() =>
      ExtractApplicantFromDigestUseCase(
        aiService: aiService,
        gigRepository: gigRepository,
        assetRepository: assetRepository,
        applicantRepository: applicantRepository,
        handleGenerator: handleGenerator,
        jsonResponseParser: const JsonResponseParserImpl(),
        digestFileReader: const DigestFileReaderImpl(),
      );

  group('Given ExtractGigsFromDigestUseCase', () {
    group('When the AI extracts every gig file', () {
      test('Then it saves each extracted gig and answers unit', () async {
        write('gigs/a.md', 'Role A');
        write('gigs/b.md', 'Role B');
        when(
          () => aiService.generateContent(prompt: any(named: 'prompt')),
        ).thenAnswer(
          (_) => TaskEither.right(
            '{"title": "Engineer", "concern": "Acme", '
            '"achievements": ["Shipped"]}',
          ),
        );
        when(() => gigRepository.create(item: any(named: 'item'))).thenAnswer((
          invocation,
        ) {
          final item = invocation.namedArguments[#item] as Gig;
          return TaskEither.right(
            GigWithHandle(handle: const GigHandle('g1'), gig: item),
          );
        });

        final result = await gigsUseCase().call(digestPath: root.path).run();

        result.isRight().should.be(true);
        final saved = verify(
          () => gigRepository.create(item: captureAny(named: 'item')),
        ).captured.cast<Gig>();
        saved.length.should.be(2);
        saved.first.title.should.be('Engineer');
        saved.first.concern!.name.should.be('Acme');
      });
    });

    group('When the repository fails to save a gig', () {
      test('Then the remaining files are still processed', () async {
        write('gigs/a.md', 'Role A');
        write('gigs/b.md', 'Role B');
        when(
          () => aiService.generateContent(prompt: any(named: 'prompt')),
        ).thenAnswer((_) => TaskEither.right('{"title": "Engineer"}'));
        when(
          () => gigRepository.create(item: any(named: 'item')),
        ).thenAnswer((_) => TaskEither.left(const ServiceFailure('db down')));

        final result = await gigsUseCase().call(digestPath: root.path).run();

        result.isRight().should.be(true);
        verify(() => gigRepository.create(item: any(named: 'item'))).called(2);
      });
    });

    group('When the AI fails for one file', () {
      test('Then that file is skipped and the other is saved', () async {
        write('gigs/a.md', 'Role A');
        write('gigs/b.md', 'Role B');
        when(
          () => aiService.generateContent(prompt: any(named: 'prompt')),
        ).thenAnswer((invocation) {
          final prompt = invocation.namedArguments[#prompt] as String;
          if (prompt.contains('Role A')) {
            return TaskEither.left(const NetworkFailure('offline'));
          }
          return TaskEither.right('{"title": "Engineer"}');
        });
        when(() => gigRepository.create(item: any(named: 'item'))).thenAnswer((
          invocation,
        ) {
          final item = invocation.namedArguments[#item] as Gig;
          return TaskEither.right(
            GigWithHandle(handle: const GigHandle('g1'), gig: item),
          );
        });

        final result = await gigsUseCase().call(digestPath: root.path).run();

        result.isRight().should.be(true);
        verify(() => gigRepository.create(item: any(named: 'item'))).called(1);
      });
    });

    group('When the digest has no gigs directory', () {
      test('Then it answers unit and saves nothing', () async {
        final result = await gigsUseCase().call(digestPath: root.path).run();

        result.isRight().should.be(true);
        verifyNever(() => gigRepository.create(item: any(named: 'item')));
      });
    });
  });

  group('Given ExtractAssetsFromDigestUseCase', () {
    group('When the AI returns no tags', () {
      test('Then the tag falls back to the relative file path', () async {
        write('assets/summary.md', '# Summary');
        write('assets/certifications/aws.md', '# AWS');
        when(
          () => aiService.generateContent(prompt: any(named: 'prompt')),
        ).thenAnswer((_) => TaskEither.right('{}'));
        when(() => assetRepository.create(item: any(named: 'item'))).thenAnswer(
          (invocation) {
            final item = invocation.namedArguments[#item] as Asset;
            return TaskEither.right(
              AssetWithHandle(handle: const AssetHandle('a1'), asset: item),
            );
          },
        );

        final result = await assetsUseCase().call(digestPath: root.path).run();

        result.isRight().should.be(true);
        final saved = verify(
          () => assetRepository.create(item: captureAny(named: 'item')),
        ).captured.cast<Asset>();
        final tags = saved.map((asset) => asset.tags.values).toList();
        tags.any((values) => values.contains('summary')).should.be(true);
        tags.any((values) => values.contains('certifications')).should.be(true);
      });
    });
  });

  group('Given ExtractApplicantFromDigestUseCase', () {
    group('When the digest holds gigs and assets', () {
      test(
        'Then it creates the applicant with both and answers its handle',
        () async {
          write('gigs/a.md', 'Role A');
          write('assets/skills/tech.md', '# Tech');
          when(
            () => handleGenerator.generateApplicantHandle(),
          ).thenReturn(const ApplicantHandle('app1'));
          when(
            () => aiService.generateContent(prompt: any(named: 'prompt')),
          ).thenAnswer((invocation) {
            final prompt = invocation.namedArguments[#prompt] as String;
            if (prompt.contains('gig/work experience')) {
              return TaskEither.right('{"title": "Engineer"}');
            }
            return TaskEither.right('{"tags": ["skills"]}');
          });
          when(
            () => applicantRepository.create(item: any(named: 'item')),
          ).thenAnswer((invocation) {
            final item = invocation.namedArguments[#item] as Applicant;
            return TaskEither.right(
              ApplicantWithHandle(
                handle: const ApplicantHandle('app1'),
                applicant: item,
              ),
            );
          });
          const applicant = Applicant(name: 'Alex', email: 'alex@example.com');

          final result = await applicantUseCase()
              .call(applicant: applicant, digestPath: root.path)
              .run();

          result.isRight().should.be(true);
          result
              .getOrElse((_) => const ApplicantHandle(''))
              .value
              .should
              .be('app1');
          final saved = verify(
            () => applicantRepository.create(item: captureAny(named: 'item')),
          ).captured.cast<Applicant>();
          saved.length.should.be(1);
          saved.first.gigs.length.should.be(1);
          saved.first.gigs.first.title.should.be('Engineer');
          saved.first.assets.length.should.be(1);
          saved.first.assets.first.tags.contains('skills').should.be(true);
        },
      );
    });
  });
}
