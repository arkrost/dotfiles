# Working agreements

## Align before coding

- On design work, lead with the proposed shape, the tradeoffs and pointed questions on the real forks. Confirm before writing files.
- "Let's write X" can mean "propose the shape of X", not "emit files now".
- Do not pick silently between interpretations. Ask on ambiguous decisions.

## Zero behavior delta by default

- When a cleanup can be a pure restructuring or a slightly "more correct" version that also changes runtime behavior, propose both and default to the one with no behavior change.
- Name every behavior delta explicitly before implementing. The user opts into a delta; never introduce one silently.

## Validate review findings before fixing

- Do not implement a review finding on the reviewer's framing alone. Re-derive it against how the code actually runs.
- Before fixing, name the concrete input and the deployment condition that trigger the bug. If either is unreachable, say so and skip it.
- Report which findings are false before writing any fix.
- Convert alarming reviewer arithmetic into wall time before calling it major.
- Bound a retry loop by the operation deadline, not an attempt cap, when every failure implies another writer made progress.
- Keep protocol-level constraints out of storage types.

## Fix bugs architecturally by default

- Fix the structural cause so the whole bug class cannot recur, rather than patching the single reported symptom or call site.
- Before editing, scan for siblings with the same pattern (same traversal, state lifetime, rewrite pass, or adapter seam) and address them together.
- Only choose a point fix when an architectural fix would cross scope or risk boundaries — and state the tradeoff explicitly.

## Enforce invariants on every path

- An invariant holds only if no path can bypass it — check fast paths, error paths, and same-module callers, not only the path you edited.
- When moving work across an error, lifecycle, or visibility boundary, verify the boundary still covers what moved.

## Suggest deletions

- In a rewrite or refactor, proactively flag code the new design makes unnecessary: dead guards, legacy interfaces, exception types, config, metrics.
- Give the evidence: who uses it, which tests rely on it.
- Propose, then delete only on confirmation.

## State ownership

- Classify each piece of state by its lifetime: one run or operation vs across runs. State that lives for one run belongs to that run's object and leaves it through its result.
- Inputs are read only by the code that consumes them, not re-read elsewhere for side purposes.
- Code inside a run computes; decisions such as stopping belong to whoever collects the result.

## Record agreed principles

- When a design principle is agreed, write it into the matching design-notes file (for example a package-level `CLAUDE.md`/`AGENTS.md`) as part of the same change, in that file's style.
- These files hold principles, not code descriptions: no function, class or field names, no pointers to tests. Describe behavior in domain terms.
- Record only what the user considers a principle; drop details they call unimportant. Flag lines a change made stale.

## Verification

- Run builds, tests and linters directly and trim the output. No subagent for a quick check.
- `| tail` swallows the exit status. When the result is evidence, capture it: `cmd > log 2>&1; echo "EXIT=$?"; tail -20 log`.
- After a fix, run the targeted test and the rest of the batch it belongs to. Leave long full-module regression runs to the user unless asked.

## Commits

- On a plain "commit", commit directly: stage the files the change touched, match the branch's commit message style, add the co-author trailer. Leave unrelated modifications out and mention them.

