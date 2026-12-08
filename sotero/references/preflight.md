# Preflight

Run the inspection in the same agent execution environment and project directory where Lean would run. Check the terminal's effective access, even if the host has a different shell, filesystem, or tool installation. Recheck affected observations after changes to the host or executor, permissions, project, or pinned toolchain.

## Read-only inspection

Record the following evidence. Use `unknown` for unavailable observations and `not applicable` for components the project does not use.

| Area | Inspect |
|---|---|
| Platform | OS and release, CPU architecture, and the active terminal or shell. |
| Resources | Logical CPUs, memory, and free space where project artifacts and toolchain or dependency caches would be written. Distinguish host totals from executor limits when both are visible. |
| Access | Working directory, project read access, writable locations allowed by the agent runtime, ability to launch and cancel processes, and restrictions on dependency resolution. Treat an untested capability as unconfirmed. |
| Tooling | Resolve `lean`, `lake`, and `elan` without invoking their proxies. Record locations only as needed to explain resolution or diagnose multiple installations. If elan exists, `elan --version` and `elan toolchain list` identify the manager version and locally installed toolchains. |
| Project | Read `lean-toolchain` and any effective override, the Lake configuration and manifest, and imports. If the project uses Mathlib, check the resolved revision and whether the matching sources and build artifacts are available. A checkout confirms presence, and a successful import confirms usability. |

Choose commands for the shell that the agent actually uses. Equivalent examples follow. Read resource and OS data from the available platform APIs when a command is absent or denied.

| Evidence | PowerShell on Windows | POSIX shell on macOS | POSIX shell on Linux |
|---|---|---|---|
| OS and architecture | `[System.Environment]::OSVersion.VersionString`, `[System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture` | `sw_vers`, `uname -m` | `uname -srm`, and `lsb_release -ds` when available for the distribution release |
| Compute and disk | `[System.Environment]::ProcessorCount`, `Get-CimInstance Win32_OperatingSystem` for memory, `Get-PSDrive -PSProvider FileSystem` for filesystem drives | `sysctl -n hw.ncpu hw.memsize` or `hostinfo`, and `df -h .` | `getconf _NPROCESSORS_ONLN`, `free -h`, `df -h .` |
| Tool resolution | `Get-Command lean,lake,elan -CommandType Application` | `command -v lean` and repeat for Lake and elan | Same as macOS |

An elan proxy can provision a missing toolchain even for a version query. Lake may synchronize dependencies, build artifacts, or elaborate executable project configuration. Check the effective local toolchain and prerequisites first. Obtain authorization for provisioning, downloads, or dependency changes unless the user already authorized them for this project. For versions that can be queried locally, capture `lean --version` and, when relevant, `lake --version` from the project context. Use the checked-in versions and dependencies by default.

## Execution check

1. Confirm the requested execution is in scope, the source and tools are trusted for this run, writable build locations are permitted, and any required dependencies are already provisioned or their provisioning is authorized.
2. Run a minimal theorem with the actual toolchain and project environment. In a prepared Lake project, place the check in an authorized location and use `lake env lean path/to/Smoke.lean` from the package root or the project's documented equivalent. For a standalone core file, use `lean path/to/Smoke.lean`. Use the same runtime and imports that the proof target needs. If the project depends on Mathlib, include a relevant Mathlib import and a theorem that uses it.
3. Confirm the exit result and diagnostics. Record the command, OS and tool versions, dependency revision when applicable, and smoke result. A successful smoke test establishes execution capability for that context. Check the actual targets and declarations separately.

Use **available** after the smoke test succeeds, **pending smoke test** when the tools appear ready but execution is unconfirmed, or **blocked** with the concrete missing or incompatible prerequisite. Continue the permitted specification or draft work when verification is pending or blocked.

Sources for version-sensitive behavior are the [elan manual](https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Managing-Toolchains-with-Elan/), [Lake manual](https://lean-lang.org/doc/reference/latest/Build-Tools-and-Distribution/Lake/), and [Lean platform support](https://lean-lang.org/doc/reference/latest/platforms/).
