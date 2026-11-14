---
name: writing-unit-tests
description: Rules for writing high-quality unit tests that specify one unit's behavior, stay isolated and deterministic, and don't break on harmless refactors. Use this skill every time unit tests are about to be written, whether or not the user asked for them. That includes whenever you implement a new function, class, module, feature, or bug fix and judge that it needs one or more unit tests (for example because it adds or changes behavior, the project has a test suite, or you would otherwise verify your work with tests), and whenever the user asks to write, add, update, fix, review, or improve tests, increase coverage, or do TDD. Load it before writing the first test, in any language or framework, even if the user never mentions testing.
---

# Writing Unit Tests

These rules apply to every unit test you write, including ones you decide to add on your own while implementing new code, not only ones the user explicitly requests.

A unit test is an executable specification of **one unit's behavior**, not a bug-finding tool. Unit tests document and protect a unit's behavior so it can be refactored safely. They cannot prove that components work together or are configured correctly, so for end-to-end behavior or regressions, write an integration test through the public entry point (HTTP, CLI, UI, public API) instead. Never write hybrid tests (several real units or real services wired together with assertions about internals): they break on harmless refactors and prove nothing about the user experience. A few good tests beat many bad ones, so don't add tests just to raise coverage.

## Rules

1. **One behavior per test.** Specify each behavior in exactly one test, with one logical assertion, so a behavior change means changing exactly one test. Don't assert incidental details (call order, internal calls, private state) or anything another test already covers. Several data points through one parameterized test is fine.

2. **One unit at a time, isolated and deterministic.** Replace all collaborators and external state (database, network, filesystem, clock, randomness) with test doubles. Tests must be deterministic (no sleeps, real clocks, or unseeded randomness) and must pass in any order, in parallel, and with no external resources. If the code can't be isolated, propose a small refactor (e.g. dependency injection) rather than writing a multi-unit test.

3. **Minimal, visible preconditions.** Set up only what the test needs, inline or with small named helpers, so the reader can see what drives the result. Avoid large shared setup for unrelated tests.

4. **Don't unit-test configuration** (config values, constants, annotations/decorators, routes, DI registrations). It only duplicates the configuration in a second place. If the observable behavior matters, cover it with an integration test.

5. **Name tests as Subject / Scenario / Result**, e.g. `PurchaseAction_WhenStockIsZero_RendersOutOfStockView`. Follow the language's naming convention, but keep all three parts. Never use vague names like `testPurchase`.

6. **Keep tests easy to understand.** Use Arrange / Act / Assert structure, intention-revealing names, literal expected values, and no logic (loops, conditionals) in tests. Add a short comment on the *why* when the intent isn't obvious from the code (business rule, boundary value, non-trivial mock setup). Don't comment on what the code visibly does.

7. **Derive expected behavior from requirements, not from the implementation.** Take expected values from the task description, docs, or specs, not from whatever the code currently returns, otherwise the test just mirrors the code. If the intended behavior is unclear or looks like a bug, ask or flag it instead of encoding it in a test.

8. **Stay in scope.** Test only the requested unit or change. Skip trivial code (getters, pass-throughs) and third-party or framework behavior.

## Before finishing

Run the tests. Each new test must pass, and must **fail when the behavior it specifies is broken**: check by briefly altering the code, or by writing the test first and watching it fail. A test that can't fail is worthless. Also confirm that each test checks one behavior, runs in isolation, has a Subject/Scenario/Result name, is understandable on its own, and wouldn't break on a harmless refactor.
