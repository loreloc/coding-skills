---
name: ml-code-review
tldr: Review machine learning code for correctness, quality, and fit for its users
description: Thorough, opinionated review of machine learning code, covering ML correctness (data leakage, wrong losses or metrics, train/eval mistakes, irreproducible runs), code quality, and how the code serves ML engineers, researchers, and contributors. Use whenever the user asks to review, audit, critique, or assess the quality of code that trains, evaluates, or serves models or prepares their data, whether the target is a whole codebase, a subsystem, a file, a branch, a pull request, or uncommitted changes, in any ML framework (PyTorch, JAX, TensorFlow, scikit-learn, etc.), even if the user only says "review this" and the code is ML code. Do not use for code with no machine learning in it.
---

# ML Code Review

Perform a thorough, opinionated review of a machine learning codebase, or of the part of it the user names. Report findings only: don't change any code unless the user asks for fixes.

## Scope

<!-- tool: claude -->
Requested target: "$ARGUMENTS"

- If a target is given above, review only that. It can be a path or file pattern, a subsystem such as `data pipeline` or `training loop`, a branch, a pull request, or uncommitted changes.
- If it's empty or an unfilled placeholder, review the target named in the user's message.
- If there is no target in either place, review the entire codebase.
<!-- else -->
- If the user names a target (a path or file pattern, a subsystem such as `data pipeline` or `training loop`, a branch, a pull request, uncommitted changes), review only that.
- Otherwise review the entire codebase.
<!-- end -->

For a diff, report issues the change introduces or makes worse, and read enough of the surrounding code to judge them. Mention older problems only if the change depends on them.

## Review dimensions

Evaluate the code along all of the following axes. Skip the items that don't apply to the project.

### ML correctness axes

Check these first. ML bugs rarely crash: they produce a plausible but wrong number.

- **Data leakage**: preprocessing, feature selection, or resampling fitted on validation or test data; duplicates or the same group (user, patient, document) across splits; random splits of temporal data; features that encode the target; model selection or early stopping on the test set
- **Data pipeline**: inputs and labels misaligned after a shuffle, filter, or join; preprocessing that differs between training and inference; random augmentation applied at evaluation; samples silently dropped; missing or invalid values passed through; dataloader workers sharing the same random state
- **Tensor semantics**: unintended broadcasting, reductions or softmax over the wrong axis, `reshape`/`view` used where a transpose is needed, wrong dtype or device, padding or attention masks missing or inverted
- **Loss and optimization**: probabilities passed to a loss that expects logits (or the reverse), padding counted in the loss, wrong reduction or scaling, gradients not reset or accumulated incorrectly, clipping before unscaling under mixed precision, scheduler stepped at the wrong frequency, parameters missing from the optimizer or frozen by accident, computation graph detached or retained by mistake
- **Numerical stability**: `log`, `exp`, division, or square root without protection, hand-written versions of stable built-ins (`logsumexp`, `log_softmax`), NaN or infinity hidden instead of investigated, precision too low for the operation
- **Evaluation**: dropout or batch normalization left in training mode, gradients tracked needlessly, metrics averaged over batches of unequal size, non-additive metrics (F1, AUC) averaged across batches or devices, custom metrics that deviate from the standard implementation (an established library or the benchmark's official script), metric variant left unstated (averaging, threshold, tokenization), metric unsuited to the task, baselines compared under different conditions
- **Reproducibility**: unseeded or partially seeded randomness, configuration, code version, or data version not recorded with the results, hyperparameters hardcoded away from the configuration, conclusions drawn from a single seed
- **Checkpointing and distribution**: resuming without optimizer, scheduler, or random state; weights loaded with mismatched keys ignored; data not sharded or not reshuffled per epoch across processes; metrics computed on one process and reported as global

### Technical axes

- **Code smells**: long methods, god objects, feature envy, primitive obsession, data clumps, shotgun surgery, dead code
- **Duplication**: copy-paste logic, structural duplication, near-duplicate classes or experiment scripts that should share code
- **Abstraction level**: too low (leaking internals), too high (over-engineered), mismatched levels within a single function
- **Naming**: misleading names, unclear abbreviations, overly generic names (`utils`, `helper`, `Manager`), names that describe the implementation instead of the intent. Standard mathematical or paper notation is fine when it's documented
- **Type hints**: missing, incomplete, wrong, `Any` abuse, `dict` where `dict[str, float]` is knowable
- **Docstrings**: missing on the public API, stale, restating the code instead of explaining it, tensor shapes undocumented where they aren't obvious
- **Test coverage**: untested public surface, only the happy path tested, tests that mock away the thing being tested, missing edge cases, no check that numerical code returns correct values (not just correct shapes)
- **Performance**: unnecessary copies, redundant I/O, hidden O(N²), Python loops over tensors that could be vectorized, repeated host-device transfers or synchronization in the training loop, tensors kept alive with their graph (e.g. accumulating a loss for logging), data loading that starves the accelerator, missing caching
- **Consistency**: the same concept named differently across files, different patterns for the same operation, inconsistent error handling
- **Security**: untrusted checkpoints or datasets deserialized with `pickle` or an equivalent, credentials in code, configurations, or notebooks

### Persona axes

Judge the code from each perspective and explain why the issues matter to that audience:

- **ML engineer** (building production pipelines): does this cause silent failures, surprise out-of-memory errors, hard-to-debug errors? Are the defaults bad?
- **ML researcher** (running experiments): is the configuration surface clear? Can they reproduce the results? Do names match the paper's terminology? Is the API discoverable?
- **New contributor** (first pull request): is the code navigable? Is there a clear pattern to follow? Are there unexplained magic constants? Is the test setup obvious?
- **Outside ML reader** (finds the repository on HN, Reddit, or X): would they call it spaghetti? Does it reinvent what established libraries already do well? Would they trust the reported results?

## How to review

1. **Map before judging.** Search broadly (with a search subagent, if one is available) to find the entry points, configuration, and tests. Then read the critical files in full.
2. **Trace the data end to end**: raw data, splits, preprocessing, batching, model, loss, metric, reported number. Most serious ML bugs sit at the boundaries between these steps, not inside one function.
3. **Verify each finding before reporting it.** Read the callers and the relevant configuration, and check framework behavior in the documentation of the version the project uses. Run a small check when it's cheap, but don't launch training runs or expensive jobs. If you can't confirm an issue, say so and state what would confirm it.

## Rules

- Be specific: always cite the file path and line number or range.
- Be opinionated: don't hedge with "consider maybe possibly". Uncertainty about a fact is different, so state it plainly.
- Don't praise things that are merely adequate, and don't invent issues to fill a section. If a section has no findings, say so in one line.
- Distinguish objective bugs from subjective style.
- Focus on patterns, not one-off issues: if the same problem appears in 10 files, name the pattern once and give 3 examples.
- Rank by impact on results. A bug that silently changes a reported metric outranks any code smell.

## Output format

### Executive summary

2-3 sentences on overall health and the single most important thing to fix. State what was reviewed and what wasn't.

### Major issues (must fix)

Wrong or invalid results, data loss, crashes, security holes, and anything that seriously hurts reliability, reproducibility, or quality. Numbered list, most severe first, each entry with: `file:line_range`, what's wrong, why it matters (including which results are affected, if any), and a concrete fix.

### Minor issues (nice to fix)

Grouped by category (naming, type hints, docstrings, etc.).

### Persona verdicts

One short paragraph per persona with their honest take. Skip this section when reviewing a small diff.

### Improvement plan

Ordered list of pull requests or tasks that address the findings, each with a rough size (S/M/L/XL). Put first the fixes that change results, and name the experiments that must be rerun after them. For a small diff, skip this section unless there is follow-up work.
