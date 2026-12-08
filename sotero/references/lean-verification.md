# Lean verification

## Preserve the approved mathematics

Before editing proof bodies, record the expected type for each obligation independently of the candidate proof and review the definitions it depends on. Compare each result with that reference using fully qualified names and explicit types. In Lean, use a type ascription or a small check module where it adds confidence. Keep that reference stable during proof search. Type matching against a reference that shares the candidate's altered definitions can still pass, so review changes to the referenced definitions, instances, assumptions, and imports as well.

Check quantified variables, domain, boundary cases, coercions, units, inequalities, and implied assumptions in the elaborated statement. For a substantive reformulation, establish equivalence under the approved assumptions or return it for review. Adding a hypothesis, shrinking a domain, or weakening a conclusion requires approval as a change of meaning.

When inconsistent or uninhabited premises could make an obligation vacuous, check that the relevant conjunction of assumptions is satisfiable. Prefer an explicit Lean witness under the applicable parameters or a Lean theorem of existence. Match the witness scope to the claim. An example for one parameter choice does not establish feasibility for every admissible parameter. If the assumptions conflict, report conceptual review required. If their satisfiability remains open and matters, leave the obligation unresolved.

## Run a bounded loop

- Use the project's approved attempt, total wall-time, and per-execution limits. The pilot starts at 8 attempts per obligation, 15 minutes for the cycle, and 90 seconds per incremental execution. Agree on the scope and limits before starting, including how to handle a full build that needs longer. Count proof attempts and elapsed time across retries. Resume only within the remaining budget or after approval of a new budget.
- Search the available library and use incremental checks against the pinned environment. In a prepared Lake workspace, `lake env lean path/to/Proof.lean` can check a file when its imports are available. Use the project's build target to refresh edited imports, and build the target covering all obligations before closing. Treat a waiting or yielded command as still running until it exits or is cancelled.
- Distinguish elaboration or formalization errors, proof search failures, infrastructure issues, and candidate counterexamples. Record meaningful strategy changes and diagnostics. A failed tactic gives no verdict on truth. A counterexample becomes a formal refutation once Lean certifies that the approved assumptions hold and the conclusion fails, or checks a proof of the negation.
- Enforce runtime bounds through the executor's timeout or cancellation when available. If cancellation is needed, target only the process or process tree launched for this task and confirm it ended. Tactic heartbeats bound proof computation. A wait timeout or early tool response requires checking whether the process is still running. When effective cancellation is unavailable, disclose that constraint and agree on a bounded execution scope before launching long-running autonomous checks.

## Verify and retain evidence

For each obligation, confirm it is covered by the final target and check its type against the approved reference. Run `#print axioms Fully.Qualified.Name` on the final declaration and on any non-vacuity witness, refutation, or equivalence used as evidence. Record the actual output, including transitive axioms. Inspect the candidate modules for unfinished proofs and settings that bypass checking. Use the trusted, pinned toolchain and review relevant options and diagnostics.

The default allowed list is `propext`, `Classical.choice`, and `Quot.sound`. Report which of these are used and follow a stricter project policy when applicable. Exclude `sorryAx`, `sorry` or `admit` in the deliverable proof scope, ad hoc axioms, and reliance on axioms introduced by native evaluation such as `native_decide`. Detect native trust from the axiom audit as well as the source, since the axiom names vary by toolchain and can be inherited. An unexpected axiom blocks acceptance and must be investigated. A domain assumption belongs in the explicit theorem context. A proposed change to the allowed foundations requires explicit review and documentation and cannot serve to assume the result being proved.

Record the approved specification revision, obligation ID, declaration and expected type, command and target, toolchain and dependencies, exit result and diagnostics, axiom evidence, and any witness or refutation. Keep infrastructure status alongside the obligation status. For work without Lean, report the draft and planned checks with verification pending.

Lean verifies the formal proposition under its assumptions. Use empirical evidence to assess the model's fit to data. For an external implementation, state how inputs, outputs, arithmetic, rounding, overflow, and error handling correspond to the formal model where relevant. Finite tests provide evidence about tested cases. A universal equivalence claim needs a proof of correspondence.

See [Validating a Lean Proof](https://lean-lang.org/doc/reference/latest/ValidatingProofs/) and [Axioms](https://lean-lang.org/doc/reference/latest/Axioms/).
