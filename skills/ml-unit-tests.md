---
name: ml-unit-tests
tldr: Write focused, isolated unit tests, with guidance for machine learning code
description: Rules for writing high-quality unit tests that specify one unit's behavior, stay isolated and deterministic, and don't break on harmless refactors, with guidance for machine learning, data, and scientific code. Use every time unit tests are about to be written, whether or not the user asked for them. That includes whenever you implement a new function, class, module, feature, or bug fix and judge that it needs one or more unit tests (for example because it adds or changes behavior, the project has a test suite, or you would otherwise verify your work with tests), and whenever the user asks to write, add, update, fix, review, or improve tests, increase coverage, or do TDD. Load before writing the first test, in any language or framework, even if the user never mentions testing.
---

# ML Unit Tests

These rules apply to every unit test you write, in machine learning, data, and scientific code as well as in the ordinary software around it, including ones you decide to add on your own while implementing new code, not only ones the user explicitly requests.

A unit test is an executable specification of **one unit's behavior**, not a bug-finding tool. Unit tests document and protect a unit's behavior so it can be refactored safely. They cannot prove that components work together, are configured correctly, or that a model learns well, so for end-to-end behavior, model quality, or regressions, write an integration test through the public entry point (CLI, training or evaluation script, public API) instead. Never write hybrid tests (several real units or real services wired together with assertions about internals): they break on harmless refactors and prove nothing about the user experience. A few good tests beat many bad ones, so don't add tests just to raise coverage.

## Rules

1. **One behavior per test.** Specify each behavior in exactly one test, with one logical assertion, so a behavior change means changing exactly one test. Don't assert incidental details (call order, internal calls, private state) or anything another test already covers. Several data points through one parameterized test is fine.

2. **One unit at a time, isolated and deterministic.** Replace external state (datasets, model weights, services, network, filesystem, clock) with test doubles or tiny in-memory versions, and fix random seeds. Don't mock the computation under test: run it for real on small inputs. Tests must be deterministic (no sleeps, real clocks, or unseeded randomness) and must pass in any order, in parallel, and with no external resources or special hardware. If the code can't be isolated, propose a small refactor (e.g. dependency injection) rather than writing a multi-unit test.

3. **Minimal, visible preconditions.** Set up only what the test needs, inline or with small named helpers, so the reader can see what drives the result. Avoid large shared setup for unrelated tests.

4. **Don't unit-test configuration** (config values, hyperparameters, constants, annotations/decorators, registrations). It only duplicates the configuration in a second place. If the observable behavior matters, cover it with an integration test.

5. **Name tests as Subject / Scenario / Result**, e.g. `test_normalize_when_variance_is_zero_returns_zeros`. Follow the language's naming convention, but keep all three parts. Never use vague names like `test_forward`.

6. **Keep tests easy to understand.** Use Arrange / Act / Assert structure, intention-revealing names, literal expected values, and no logic (loops, conditionals) in tests. Add a short comment on the *why* when the intent isn't obvious from the code (domain rule, boundary value, numerical tolerance, non-trivial setup). Don't comment on what the code visibly does.

7. **Derive expected behavior from requirements, not from the implementation.** Take expected values from the task description, docs, papers, or a small case worked out by hand, not from whatever the code currently returns, otherwise the test just mirrors the code. Where an established standard or reference implementation exists, as for common metrics, check that results are consistent with it. If the intended behavior is unclear or looks like a bug, ask or flag it instead of encoding it in a test.

8. **Check that results are right, not just that the code runs.** Numerical and data code often fails silently, returning a plausible but wrong result. Assert values or properties that must hold, not only shapes, types, or the absence of errors. Choose inputs that would expose a mistake, and compare floating-point values with a justified tolerance.

9. **Stay in scope.** Test only the requested unit or change. Skip trivial code (getters, pass-throughs) and third-party or framework behavior.

## Before finishing

Run the tests. Each new test must pass, and must **fail when the behavior it specifies is broken**: check by briefly altering the code, or by writing the test first and watching it fail. A test that can't fail is worthless. Also confirm that each test checks one behavior, runs in isolation, has a Subject/Scenario/Result name, is understandable on its own, and wouldn't break on a harmless refactor.
