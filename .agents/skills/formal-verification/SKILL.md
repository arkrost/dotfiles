---
name: formal-verification
description: Defines what to verify and how across formal models, property tests, trace validation, and runtime guards. Use when designing, auditing, or reviewing TLA+ specs, formal verification, actor protocols, security/isolation invariants, or closing verification gaps on a subsystem.
---

# Formal Verification Standard

Verification works as a layered pyramid. No single layer covers everything — bugs hide at the **seams** between a formal model's abstraction boundary and the real code below it.

## 1. Choose the right layer for each bug class

| Bug class | Right tool | Why |
|---|---|---|
| Concurrency, actor lifecycle, retries, leaks, liveness | **TLA+ (TLC)** | Exhaustive / deep state-space search over interleavings |
| Propagation / classification algebras across many branches (sensitivity, taint, permissions) | **Branch-agnostic TLA+ model + code conformance test** | Exhaustively verifies the abstract rules without duplicating handlers, while a conformance test enforces each real handler obeys its declared rule |
| Model-to-code drift on stateful actors | **Trace validation** | Replays real actor snapshots against the TLA+ spec |
| Compiler/registry seams, nested ASTs, permissions, arithmetic/DoS | **Property & adversarial tests** | Runs real code & real dependencies; catches integration quirks and `Int` edge cases |
| Scale, degenerate shapes, JVM stack depth, algorithmic DoS | **Shape & resource-safety stress tests** | Exercises deep chains, wide fan-out, and deep AST/ref chains against real code; TLA+ uses tiny domains and cannot catch `StackOverflowError` or `O(N²)` |
| Stateful caches, lazy init, memoization, external/legacy adapters | **Metamorphic & differential property tests** | Enforces order-independence, non-poisoning, and agreement with a simple oracle over generated edge-case inputs |
| Parallel rewrites / A/B replacements of legacy engines | **Generative differential fuzzing vs legacy** | Compares generated expressions, format combinations, and deep layered compositions on the same fixture to catch silent parity drift missed by hand-written suites |
| Timeouts, backoffs, stop-guards, and refresh invalidations abstracted out of TLA+ | **Two-sided boundary tests** | Verifies both trigger/reclamation and block/quiet sides (e.g. does not retry 1ms early, does not notify on unchanged refresh, refuses `StopService` while live yet self-stops on `ReceiveTimeout` when abandoned) |
| Security invariants (auth, cross-user isolation) | **Runtime fail-closed `check`** | Guarantees a new bug fails closed instead of silently leaking data |
| Unbounded graph/tree/algebra proofs beyond finite TLC bounds | **Lean 4** | Proves properties for all sizes; skip for local logic or integration seams |

## 2. Close every trust boundary

Every formal model abstracts away code below it (compilers, registries, parsers, external adapters). Those abstractions are **trust boundaries**.

For each TLA+ model, maintain a **Trust Boundaries** table (`Assumption -> Code enforcement`) in the subsystem's `AGENTS.md`:
- **Cover every changed subsystem, branch, and leaf data source**: audit every non-trivial component touched by a change — including shared libraries, secondary leaf/remote data sources, and wrappers around legacy/external engines — not only the main actor or primary data source. Never assume a remote/external service enforces access checks because a `userId` is passed; verify the downstream implementation or gate before demanding. Enforce **100% registry/branch coverage automatically** in invariant suites (instrument the real branch/handler list and fail the test if any branch was never exercised) so newly added or overlooked handlers cannot silently bypass verification.
- **Test seams with real dependencies**, never simplified mocks that erase legacy quirks or bypass production security loaders (e.g. run invariant suites through the real leaf loaders and registries, not mock `sensitiveSpecIds` flags or raw stubbed sources).
- **Fuzz adversarially**: inject foreign user/tenant contexts on **leaves, reference nodes, and intermediate wrappers** (check every AST-rewriting pass so an earlier pass cannot erase a restriction before a later pass validates it), preserve intentional overrides (e.g. locale), include extreme numeric bounds (`Int.MIN_VALUE`, `Int.MAX_VALUE`, `±1_000_000_000`), cycles, and enforce a strict time budget to catch unbounded loops. Always assert **minimum-hit branch coverage counters** at the end of every randomized or fuzz test (e.g., `assertTrue(cacheHits > 0)`, `assertTrue(retriableRetries > 0)`, `assertTrue(invalidationCount > 0)`), so a miswired hook or empty input cannot let the test pass vacuously on zeros.
- **Stress degenerate shapes for both single-item and full-batch/column queries**: exercise every real branch/handler on deep chains for **both** single endpoints (root and deepest leaf, hitting top-down and bottom-up stack depth) **and full-column / all-row batches** (catching `O(N²)` per-row walks and allocations that pass on 2-row endpoint queries), plus wide fan-out and deep reference chains; assert zero `Error`/`StackOverflowError` escapes, bounded traversal work/structure, and a strict time budget. Because a fixed stress depth can pass by JVM stack-frame luck on shallower call stacks, pair stress tests with a **structural/runtime bound** (e.g. compile-time DAG handles or per-spec active recursion depth `<= 2`) that fails even on a 3-node tree if a handler introduces unbounded recursion.
- **Enforce metamorphic purity laws and differential oracles on stateful caches and adapters**: verify *order independence* (`f(x)` yields the same result regardless of query order or prior calls on other inputs), *non-poisoning* (an out-of-window, empty, or failing input never corrupts subsequent calls), *domain bounds/additivity*, and *differential agreement* against a small brute-force reference oracle over generated edge-case inputs (empty, sparse/exception-only, multi-year, DST) — this exposes latent bugs in wrapped legacy/external libraries that code review misses.
- **Pair resource/DoS bounds with algebraic accuracy invariants**: whenever a fix caps precision, size, or work (e.g. `MathContext`, truncation, depth/node budgets), test both the hostile DoS input *and* the mathematical/parity invariant on normal and high-precision edge cases (e.g. `stdevp([c, ..., c]) == 0` for 16-digit `c`), so hardening never silently corrupts valid outputs.
- **Test both sides of every gate, backoff, timeout, and invalidation — including superclass hooks**: whenever TLA+ abstracts wall-clock time or superclass lifecycle, add the timing/reclamation contract to Trust Boundaries, audit every superclass caller of any overridden hook (e.g. `canStopNow()` used by both `StopService` and `ReceiveTimeout`), and write paired tests for both the *trigger/reclamation* side and the *block/quiet* side (1ms before backoff does not retry; unchanged refresh does not emit `onChange`; abandoned actor self-stops on timeout while live actor refuses `StopService`).
- **Differentially fuzz parallel rewrites against legacy**: when replacing a legacy engine behind a flag, run deterministically generated expressions, format combinations, and stacked multi-layer compositions against both implementations on the same fixture to catch silent value divergences beyond existing unit suites.
- **Verify self-declared handler rules against a branch-agnostic model**: when handlers/branches self-declare a classification (`NONE`, `TRANSITIVE`, `MULTI_ROW`, etc.), never trust the annotation by convention — pair an abstract TLA+ propagation model with a conformance test on the real handlers (structural graph checks + guarded runtime context that fails if a handler exceeds its declared capability).
- **Mirror every security invariant in runtime code** with a cheap fail-closed `check(...)` at the boundary (e.g. before recording demand and before emitting a reply).

## 3. Trace validation standard

Manual scenarios alone miss interleavings. Every trace-validated actor must have:
1. **Targeted scenarios** covering each high-risk path (expiry, revoke, failure/break, multi-user isolation).
2. **Generative randomized schedules** (multiple fixed seeds) mixing subscribe, patch, access changes, input updates, stale/held polls, and unsubscribe — each validated by TLC. Avoid short wall-clock polling windows (e.g. `receiveOne(20ms)`) that make traces non-reproducible under CI load; wait deterministically on expected replies and drain/record any in-flight replies before `Unsubscribe`.

## 4. Verification checklist

Before considering a subsystem's verification complete:
- [ ] Every formal property states the concrete harm it prevents (data leak, subscription leak, hung client).
- [ ] Every new invariant or guard was **proven able to fail** (intentional temporary break or permanent negative `.cfg`/test).
- [ ] No invariant was weakened and no bound was shrunk just to silence TLC.
- [ ] Every model assumption below the abstraction boundary — plus every leaf/remote data source, changed stateful cache, or external adapter — is listed in the subsystem's Trust Boundaries table and pinned by a real-dependency test (with an automated 100% branch/handler coverage check).
- [ ] Self-declared handler/branch rules (e.g. sensitivity, taint, single-row) are verified by a conformance test against a branch-agnostic model, not trusted by convention.
- [ ] Adversarial and randomized/fuzz tests cover nested foreign contexts (including reference and wrapper nodes across rewrite passes), extreme parameter bounds, cycles, a time budget across all leaf sources, and **minimum-hit branch coverage assertions** so no fuzz branch can pass vacuously on zeros.
- [ ] Shape & resource-safety stress tests cover every real branch on deep chains (both root/leaf endpoints AND full-column/all-row batches to catch `O(N²)`), wide fan-out, and deep AST/reference chains with zero `Error`/`StackOverflowError` escapes, bounded work, and a time budget.
- [ ] Stateful caches, memoization layers, and external adapters pass metamorphic purity laws (order-independence, non-poisoning, bounds/additivity) and/or differential oracle checks over generated edge-case inputs.
- [ ] Every resource/DoS cap (`MathContext`, size/depth limit) is paired with an accuracy/parity invariant test on valid high-precision or boundary inputs; parallel rewrites include generative differential tests against legacy.
- [ ] Every gate, backoff, timeout, invalidation, or overridden superclass lifecycle hook (especially when time is abstracted out of TLA+) has paired tests for both trigger/reclamation and block/quiet behavior.
- [ ] Every security invariant has a fail-closed runtime `check` at the code boundary.
- [ ] Trace validation includes both targeted scenarios and deterministic-seed randomized multi-user schedules.
- [ ] Code references (`File.kt#symbol`) in specs match the current codebase.
