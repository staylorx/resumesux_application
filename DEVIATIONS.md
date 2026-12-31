# Deviations

Deliberate divergences between this repo and the
[Dart/Flutter Bible](https://github.com/taybiz/dart-flutter-bible) — places where the
code and the doctrine disagree and **this repo must live with it** (bible §1.3).

This file is the record. `AGENTS.md` points here and does not repeat anything from here
(§1.3 D.R.Y.). A divergence that is a **fixable defect** — the code is clearly in the
wrong — is never an entry here; it is a terse item on the repo's queue to go and fix.

Each entry names **the rule and the divergence**, and says why it stands, so a later
agent stops fighting it.

## 1. Error style — the unrun `TaskEither` at the seam, not `Future<Either<...>>` (§4.6, §4.9)

**The rule.** Bible §4.6 makes `Future<Either<Failure, T>>` the default public seam —
repository contract methods and use-case `call()` signatures are `Future<Either<...>>`,
never `TaskEither<...>`, and the implementation terminates its own chain with `.run()`.
Bible §4.9 permits a package to hand the consumer the unrun `TaskEither` instead — not a
violation *provided it declares it* — and §10.20 requires that declaration in the barrel
doc comment, the README, and, on any deviation from the default, this file.

**The divergence.** Every repository contract and every use case in `lib/src/` presents
the unrun `TaskEither<Failure, T>`; the consumers (`bin/resumesux.dart`, the TUI) call
`.run()` (or `fold`) at their own boundary. No repository method or use case returns
`Future<Either<...>>`. The two non-async services are outside the seam: `HandleGenerator`
mints handles synchronously, and `DatabaseService` is the raw document-store port whose
`Future` methods are wrapped by the repository implementations. Nothing throws across a
use-case boundary; failures are `Failure` values.

**Why it stands.** The package is a pure-Dart application layer whose consumers are the
estate's own CLI/TUI entrypoints, which compose the chains before running them; the seam
is declared in the same words in `lib/resumesux_application.dart`, the README, and
`AGENTS.md`, so a consumer is never left to discover it. Handing back a `Future<Either>`
would change every public signature and every call site for no behavior gain.

*Revisit trigger:* a consumer that only ever `fold`s the result, or a third-party
published consumer — terminating the chain inside the implementation would become the
cheaper seam. That is a breaking API change and starts with a queue item, not a drive-by
rewrite.
