# Changelog

All notable changes to **Sotero** will be documented in this file.

## [1.0.0] - 2026-12-08

### Added
- Bilingual documentation (`README.md`, `README.es.md`), MIT `LICENSE`, `CHANGELOG.md`, and release notes (`docs/release-notes-v1.0.0.md`).
- Guided Windows setup and verification script (`scripts/setup-windows.ps1`) supporting Codex (`~/.agents/skills/sotero`), Antigravity (`~/.gemini/config/skills/sotero`), safe backup/rollback upgrades, and optional pinned Lean `v4.36.0` + Mathlib cache provisioning.
- Cross-platform release validator (`scripts/validate-release.py`) checking frontmatter, internal links, deterministic release ZIP/SHA-256 integrity, and full Lean pilot + negative controls (`N1`–`N5`).
- GitHub Actions workflow (`.github/workflows/verify.yml`) running skill/archive validation and the `examples/weighted-index/` Lean pilot on `ubuntu-latest` and `windows-latest` with `contents: read` permissions.
- Complete verified pilot in `examples/weighted-index/` certifying obligations `P1`–`P5` and `W1` (`[propext, Classical.choice, Quot.sound]`), negative controls `N1`–`N5`, clean-copy reproduction, and Windows process-tree cancellation probe (`cases/cancellation_probe.py`).

### Changed
- Polished `sotero/references/preflight.md` with agent-agnostic phrasing across Codex, Antigravity (`agy`), and other Agent Skills runtimes.
- Expanded `docs/FME_Instalacion_y_Pruebas_Windows.md` and `docs/FME_Validacion_v1.0.0.md` with Codex CLI `0.174.0` and Antigravity CLI `1.5.26` compatibility evidence, upgrade/rollback guides, and sandbox/permission findings.
- Renamed unused local binder names `_hx` and `_hy` in `WeightedIndex.p3` (`examples/weighted-index/WeightedIndex/Proofs.lean`) to eliminate compiler warnings without changing any type or signature.
- Promoted `sotero/SKILL.md` `metadata.version` from `0.1.0-alpha` to `1.0.0` and replaced `dist/FME-v0.1.0-alpha.zip` with `dist/sotero-v1.0.0.zip` and `dist/sotero-v1.0.0.zip.sha256`.

## [0.1.0-alpha] - 2026-12-08

### Added
- Initial portable skill (`sotero/SKILL.md`, `sotero/references/preflight.md`, `sotero/references/lean-verification.md`, `sotero/assets/specification-template.md`) implementing the 6-phase Formal Mathematical Engineering methodology.
- Design brief, weighted-index pilot specification, Windows installation/testing protocol, and macOS alpha validation report.
