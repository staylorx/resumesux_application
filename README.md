# ResumesUX Application Layer

Contracts and use cases for ResumesUX clean architecture. This package provides the application layer with functional error handling using `fpdart`'s `TaskEither` type, repository abstractions, and use case implementations.

## Error style

This package presents **FP-style tuples**: every repository, service and
use-case call returns `TaskEither<Failure, T>`; `.run()` it for
`Future<Either<Failure, T>>`. The barrel's doc comment
(`lib/resumesux_application.dart`) is the authority, and the departure from the
`Future<Either<Failure, T>>` default is recorded in
[`DEVIATIONS.md`](DEVIATIONS.md).

## Overview

The application layer orchestrates domain logic using functional programming patterns. All asynchronous operations return `TaskEither<Failure, T>` to ensure errors are explicitly handled and flow through the pipeline.

## Key Features

- **Functional error handling**: All repository and service methods return `TaskEither<Failure, T>`
- **Use case implementations**: Business logic encapsulated in reusable use case classes
- **Repository contracts**: Abstract interfaces for data access (applicants, applications, job requirements, etc.)
- **AI service integration**: Abstract AI service with provider support (LM Studio, Ollama, etc.)
- **Handle generation**: Abstract `HandleGenerator` for creating unique entity identifiers
- **Failure hierarchy**: Structured failure types for different error scenarios

## Getting started

```sh
dart pub get
dart test
dart run bin/resumesux.dart --help
```

Providers (base URL and model list) come from `config.yaml`; each provider's
API key is read from the environment as `RESUMESUX_<PROVIDER>_KEY` (see
`.env.example`). This repo's local wiring is in [`AGENTS.md`](AGENTS.md); the
doctrine the code is built to is the
[Dart/Flutter Bible](https://github.com/taybiz/dart-flutter-bible).

## Dependencies

- `fpdart`: Functional programming utilities
- `equatable`: value equality for the `Failure` hierarchy and domain classes
- `resumesux_domain`: Domain entities and value objects (git dependency, pinned to a commit)
- `args`, `dotenv`, `http`, `yaml`: CLI argument parsing, `.env` loading, HTTP inference calls, config parsing

## Testing

Run tests with `dart test`. The suite covers the architecture boundary gate
(`test/architecture_test.dart`), the failure hierarchy contract
(`test/failure_test.dart`), the config repository implementation, the HTTP AI
service, the fitness and grade scorers, and the dependency-licence gate
(`test/dependency_license_test.dart`). There are no use-case or
repository-contract tests yet.

`test/fixtures/` holds the sample data the use cases read — `digest/<persona>/gigs|assets`,
`jobreqs/<employer>/<role>`, and `output/` example resumes. It is synthetic test data; the real
career corpus stays in the vault, not in this repo. See `test/fixtures/README.md`.


### Fitness screening (persona → job)

`tool/fitness/run_fitness.dart` scores every persona fixture against every job fixture and reports per-pair pass-rates, accuracy, and false-accepts. It is the guardrail for the "reject a heavy-equipment operator for a data-scientist job (and vice versa)" requirement.

Run the full matrix (default model, 1 run per pair):

```sh
dart run tool/fitness/run_fitness.dart --provider ollama
# --runs N         repeat each pair N times to measure variance
# --job <substr>   restrict to one job column (e.g. "Data Scientist")
# --persona <substr> restrict to matching persona rows
# --model <name>   override the provider default model
# --out <path>     write a JSON report (per-pair pass-rates + totals)
```

Default screening model: `qwen3.5:9b` (config.yaml → `providers.ollama.models`; fast, and strict enough for near-miss rejection). Other local models stay selectable via `--model`.

**Verified result (qwen3.5:9b, 2 runs × 48 pairs = 96 verdicts):** 100.0% accuracy, 0 false-accepts, 0 parse failures. All 6 diagonal fits accepted; all 42 mismatches rejected; every cross-case (data-scientist ⇄ heavy-equipment, line-cook, nurse, teacher, backend, bootcamp, enthusiast → both) rejected. `ML Bootcamp Grad` is now handled correctly by the strict weak-qualifier rule in `FitnessScorer` (basic/entry-level skills do not count as a fit).

The generated-application quality gate lives in `GradeScorer` (`tool/fitness/grade_content.dart`): it grades whether a produced application concretely covers a job's required skills (fit threshold = strict majority), and returns per-skill covered/missing.

## License

Apache License 2.0
