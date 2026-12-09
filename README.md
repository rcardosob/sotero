# Sotero — Formal Mathematical Engineering Skill

[Español (README.es.md)](README.es.md)

**Sotero** is a portable Agent Skill for **Formal Mathematical Engineering (FME)**: collaborating with a human to turn real-world mathematical problems into explicit specifications and proof obligations, formalizing them in **Lean 4**, auditing axiom dependencies and non-vacuity, and keeping project artifacts reproducible.

---

## Requirements

- **Skill-only usage (conceptualizing, specifying, modeling, drafting):** Only a compatible Agent Skills runtime (such as Codex CLI or Antigravity CLI `agy`) is required. You can design specifications and prepare Lean drafts even before installing Lean.
- **Formal verification (`examples/weighted-index/` pilot or your own Lean 4 projects):**
  - `elan`, **Lean 4** (`leanprover/lean4:v4.36.0` in the verified pilot), and **Lake**.
  - **Mathlib** pinned to the project's `lake-manifest.json` (revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` in `examples/weighted-index/`).
  - **Disk space (measured on Windows x64):** `3.16 GiB` for the `v4.36.0` toolchain plus `6.82 GiB` for `examples/weighted-index/.lake` (`~9.98 GiB` total; keep at least **12 GiB free**).
  - **Initial Mathlib cache:** Fetching prebuilt Mathlib artifacts (`lake exe cache get`) downloads ~8,300–9,116 cached files so Lake does not compile Mathlib from source.
- **Avoid accidental downloads when inspecting versions:** An `elan` proxy (`lean --version` or `lake --version`) can trigger a toolchain download if a project's `lean-toolchain` is not installed yet. Always check `Get-Command lean,lake,elan` (or `command -v`) and `elan toolchain list` first.
- **Pre-provisioning & smoke test:** Install `elan`, the pinned toolchain, and Mathlib cache before starting autonomous proof loops, then confirm execution readiness from the project root with:

```powershell
lake env lean Smoke.lean
```

---

## Quickstart & Installation

### 1. Guided Setup on Windows (recommended from a cloned repo or release source)

`scripts/setup-windows.ps1` runs a read-only preflight first, announces every file write or download upfront, installs `sotero/` to the selected agent's global directory, and optionally provisions `elan`, Lean `v4.36.0`, Mathlib cache (without modifying `lake-manifest.json`), and `Smoke.lean`.

```powershell
# Skill + Lean/Mathlib pilot verification for Codex CLI (~/.agents/skills/sotero)
.\scripts\setup-windows.ps1 -Agent Codex -WithLean

# Skill + Lean/Mathlib pilot verification for Antigravity CLI (~/.gemini/config/skills/sotero)
.\scripts\setup-windows.ps1 -Agent Antigravity -WithLean

# Install skill for both agents (omit -WithLean for skill-only setup)
.\scripts\setup-windows.ps1 -Agent Both -WithLean
```

### 2. Manual Installation from Release ZIP (Windows, macOS, and Linux)

Download `sotero-v1.0.0.zip` and `sotero-v1.0.0.zip.sha256` from [GitHub Releases](https://github.com/rcardosob/sotero/releases), verify the checksum, and copy the `sotero/` folder to your agent's skill directory (`sotero/SKILL.md`).

**Windows (PowerShell):**

```powershell
Get-FileHash -LiteralPath '.\sotero-v1.0.0.zip' -Algorithm SHA256
Get-Content -LiteralPath '.\sotero-v1.0.0.zip.sha256'

$extractDir = Join-Path ([System.IO.Path]::GetTempPath()) ('sotero-' + [guid]::NewGuid())
Expand-Archive -LiteralPath '.\sotero-v1.0.0.zip' -DestinationPath $extractDir -ErrorAction Stop
# Codex (and shared): $HOME\.agents\skills\sotero
# Antigravity global: $HOME\.gemini\config\skills\sotero
$destDir = Join-Path $HOME '.agents\skills\sotero'
if (Test-Path -LiteralPath $destDir) { throw "Already exists: $destDir" }
New-Item -ItemType Directory -Path (Split-Path $destDir -Parent) -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $extractDir 'sotero') -Destination $destDir -Recurse -ErrorAction Stop
Remove-Item -LiteralPath $extractDir -Recurse -Force
```

**macOS / Linux (`bash`):**

```bash
# Verify checksum (use `shasum -a 256 -c` on macOS)
sha256sum -c sotero-v1.0.0.zip.sha256

tmp_dir="$(mktemp -d)"
unzip -q sotero-v1.0.0.zip -d "$tmp_dir"
# Codex global: ~/.agents/skills/sotero | Antigravity global: ~/.gemini/config/skills/sotero
dest_dir="$HOME/.agents/skills/sotero"
mkdir -p "$(dirname "$dest_dir")"
cp -R "$tmp_dir/sotero" "$dest_dir"
rm -rf "$tmp_dir"
```

### 3. Install with GitHub CLI (`gh skill install`, preview in `gh 2.96.0`)

GitHub CLI `2.96.0` includes `gh skill install` (preview). Because Sotero lives at `sotero/SKILL.md` rather than `skills/sotero/SKILL.md`, specify the skill path or pinned version:

```powershell
# Pin to release tag v1.0.0 (use --agent antigravity-cli for Antigravity)
gh skill install rcardosob/sotero sotero/SKILL.md --pin v1.0.0 --agent codex --scope user
```

From a local clone, `gh skill install . sotero --from-local --agent codex --scope user` was also verified (`EXIT=0`). If your `gh` version does not support `gh skill` (preview) or fails on your platform, use the release ZIP method above.

### Upgrade & Rollback

Back up the existing directory (`Move-Item $destDir "$destDir.bak-<timestamp>"`) before copying a new version, and verify SHA-256 hashes. To roll back, delete the new folder and move the backup back (or re-extract the previous release ZIP). Full instructions are in [docs/FME_Instalacion_y_Pruebas_Windows.md](docs/FME_Instalacion_y_Pruebas_Windows.md).

---

## Short Usage Example & Pilot

Invoke Sotero explicitly (`$sotero` in Codex or `/sotero` in `agy`) or ask to formalize and prove properties in Lean 4:

1. **Conceptualize & Specify:** Agree on domains, boundary cases, and natural-language obligations.
2. **Model & Approve:** Review variables, quantifiers, units, assumptions, non-vacuity requirements, and autonomy limits (`attempts`, `wall time`, `per-command timeout`) before writing Lean code.
3. **Formalize & Verify:** Map obligation IDs to fully qualified Lean declarations, keep an independent type/definition check (`WeightedIndex/Specification.lean`), iterate within budget, and audit axioms (`#print axioms`, default policy: `propext`, `Classical.choice`, `Quot.sound`).

The verified pilot lives in [`examples/weighted-index/`](examples/weighted-index/) (specification in [docs/FME_Piloto_Indice_Ponderado.md](docs/FME_Piloto_Indice_Ponderado.md); validation evidence in [docs/FME_Validacion_v1.0.0.md](docs/FME_Validacion_v1.0.0.md)):

```powershell
cd examples/weighted-index
lake env lean Smoke.lean
lake build
lake env lean WeightedIndex/Audit.lean
```

It certifies obligations **P1–P5** (bounds, non-strict monotonicity, zero/one characterizations) and **W1** (non-vacuity witnesses) alongside isolated negative controls `cases/N1.lean`–`N5Definition.lean` (counterexample refutation, vacuous/inconsistent premises, transitive `sorryAx`, unapproved axiom, and statement/definition drift).

---

## Verified Compatibility Matrix

| Agent / Platform | Tested Version | Discovery & Workflow | Lean Execution | Status & Notes |
| --- | --- | --- | --- | --- |
| Codex CLI (Windows x64) | `0.174.0` | Verified (project & `~/.agents/skills/sotero/`) | Verified (`Smoke.lean`, `Audit.lean`, `EXIT=0`) | **Verified.** Requires `PATH` inherited or explicit tool paths if session isolates user `PATH`. |
| Antigravity CLI `agy` (Windows x64) | `1.5.26` | Verified (project `.agents/skills/` with `.git`, `~/.gemini/config/skills/sotero/`, & `~/.agents/skills/sotero/`) | Verified (`Smoke.lean`, `Audit.lean`, `EXIT=0`) | **Verified.** Under Windows standard sandbox, `%USERPROFILE%\.elan` requires non-sandboxed approval; headless `agy -p` requires `permissions.allow` or `--dangerously-skip-permissions`. |
| macOS `x86_64` | `v0.1.0-alpha` | Partial (static validation & read-only preflight) | Not run | **Partial** (no Lean installed during initial test). |
| Ubuntu Linux | `ubuntu-latest` | — | Defined in [`.github/workflows/verify.yml`](.github/workflows/verify.yml) | **CI defined** (interactive agent runs pending). |
| Other Agent Skills runtimes | — | Not run | Not run | **Unverified.** See self-test protocol in [docs/FME_Instalacion_y_Pruebas_Windows.md](docs/FME_Instalacion_y_Pruebas_Windows.md). |

---

## Scope & Limits of Lean Certification

- **What Lean certifies:** Deductive validity of the formalized statements under the declared Lean definitions, explicit hypotheses, and audited axioms (`propext`, `Classical.choice`, `Quot.sound`), with no `sorryAx` or `native_decide`.
- **What Lean does NOT certify:** That the mathematical model matches real-world data or user intent (human approval is mandatory), empirical performance, or equivalence to an external Python/TypeScript/floating-point implementation without separate correspondence evidence and rounding analysis.

---

## License

Released under the [MIT License](LICENSE).
