---
name: sotero
description: >-
  Use when asked to use or review the Sotero skill ("usa la skill sotero",
  "revisa la skill sotero", "usa sotero para..."). Sotero applies Formal
  Mathematical Engineering to specify mathematical models and their proof
  obligations and to formalize, prove, or audit results in Lean 4.
metadata:
  version: "0.1.0-alpha"
---

# Formal Mathematical Engineering

Work with the user to define what the mathematics means. Use Lean to check proofs of the resulting statements. Keep project models, proofs, configuration, and evidence in the project. Use the project's documentation format or the [specification template](assets/specification-template.md).

When asked to review the skill itself, inspect these instructions and their references. When asked to use Sotero without a task or prior context, ask what the user wants to model, formalize, or review.

## Workflow

Run the [preflight](references/preflight.md) at the start of mathematical work. Complete its execution check before verifying and repeat affected checks after a change of environment, project, or toolchain. Record whether verification is available, pending a smoke test, or blocked.

1. **Conceptualize.** Agree on the problem, intended use, and scope.
2. **Specify.** State success criteria in natural language, including boundary cases and any domain choices that affect the result.
3. **Model.** Make domains, units, definitions, quantified variables, assumptions, and constraints explicit. Assign an ID to each proof obligation and identify where non-vacuity matters. Obtain explicit approval of the specification, obligations, and scope of autonomy before writing or editing Lean formalizations for them. Record what the approval covers. For a later-phase entry, use the existing artifacts as evidence and confirm that approval covers the work in scope.
4. **Formalize.** Map obligation IDs to fully qualified Lean declarations. Check the first translation against the approved model before investing in proofs. Preserve the reviewed definitions and expected theorem types outside the proof edits so the final checks can detect drift. With approval, prepare Lean drafts even if the toolchain is unavailable. Mark those drafts as pending verification and record the reason.
5. **Verify and iterate.** Use the [Lean verification reference](references/lean-verification.md) for candidate proofs, counterexamples, non-vacuity, and evidence. Choose tactics, lemmas, and equivalent reformulations within the approved scope. Justify equivalence when a reformulation changes the presentation. Send changes to the mathematical meaning back for human approval.
6. **Consolidate.** Deliver the model, obligation results, Lean sources and pinned configuration where applicable, and execution and axiom evidence. Request final review. Report the deductive result, any empirical validation, and any evidence linking an external implementation to the model on their respective merits. Account for numerical precision and rounding when assessing that link.

## Criteria for closing an obligation

- **Demonstrated** requires effective execution covering the actual declaration, correspondence with the approved statement and model, an audited proof within the approved axiom policy, and evidence of non-vacuity when relevant.
- **Refuted** requires a Lean proof of the negation or a certified counterexample satisfying the approved hypotheses and violating the conclusion. A computational finding, even with exact arithmetic, remains a candidate until certified.
- **Unresolved** applies when the allotted proof search ends without a verified result. **Conceptual review required** applies when the model or obligation needs human revision. An unavailable toolchain or unrun check leaves the verification pending and the infrastructure reason recorded.

Agree on configurable limits for attempts, wall time, and per-command runtime before the autonomous cycle. Stop when the objectives are verified, a relevant refutation or conceptual blocker is found, infrastructure prevents progress within scope, or the budget is exhausted. Report which obligation remains open. Repeating the same diagnostic calls for a changed strategy or a stop.
