# Sotero v1.0.0

First stable release of **Sotero**, a portable Agent Skill for Formal Mathematical Engineering (FME) with Lean 4.

## Highlights

- **Verified Methodology (`sotero/`):** Six-phase workflow (`Conceptualize`, `Specify`, `Model`, `Formalize`, `Verify and iterate`, `Consolidate`) with read-only preflight, non-vacuity checks, independent type/definition drift detection, bounded proof loops, and `#print axioms` auditing.
- **Verified Pilot (`examples/weighted-index/`):** Pinned to Lean `v4.36.0` and Mathlib `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`, proving obligations `P1`–`P5` and `W1` using only `[propext, Classical.choice, Quot.sound]`, plus isolated negative controls `N1`–`N5`.
- **Agent Compatibility (Windows x64):** Tested end-to-end on **Codex CLI `0.174.0`** and **Antigravity CLI `agy` `1.5.26`** (project `.agents/skills/sotero/`, `~/.agents/skills/sotero/`, and `~/.gemini/config/skills/sotero/`).
- **Tooling & CI:** Guided Windows installer (`scripts/setup-windows.ps1`), release validator (`scripts/validate-release.py`), bilingual documentation (`README.md` / `README.es.md`), MIT `LICENSE`, and `.github/workflows/verify.yml` (`ubuntu-latest` + `windows-latest`).

## Checksums

Verify `sotero-v1.0.0.zip` against `sotero-v1.0.0.zip.sha256` before extracting.
