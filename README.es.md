# Sotero — Skill de Ingeniería Matemática Formal (FME)

[English (README.md)](README.md)

**Sotero** es una Agent Skill portable para **Ingeniería Matemática Formal (FME)**: colaborar con el usuario para traducir problemas reales a especificaciones matemáticas y obligaciones de prueba explícitas, formalizarlas en **Lean 4**, auditar sus axiomas y no vacuidad, y conservar artefactos reproducibles en cada proyecto.

---

## Requisitos

- **Solo la skill (conceptualización, especificación, modelado y borradores):** Basta un agente compatible con Agent Skills (como Codex CLI o Antigravity CLI `agy`). Puedes definir especificaciones y preparar borradores en Lean incluso antes de instalar Lean.
- **Verificación formal (piloto `examples/weighted-index/` o tus propios proyectos Lean 4):**
  - `elan`, **Lean 4** (`leanprover/lean4:v4.36.0` en el piloto verificado) y **Lake**.
  - **Mathlib** fijado al manifiesto `lake-manifest.json` del proyecto (revisión `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` en `examples/weighted-index/`).
  - **Espacio en disco (medido en Windows x64):** `3.16 GiB` para la toolchain `v4.36.0` y `6.82 GiB` para `examples/weighted-index/.lake` (`~9.98 GiB` en total; se recomiendan al menos **12 GiB libres**).
  - **Caché inicial de Mathlib:** Obtener la caché precompilada (`lake exe cache get`) descarga ~8,300–9,116 archivos para evitar compilar Mathlib desde cero.
- **Evitar descargas accidentales al consultar versiones:** Los proxies de `elan` (`lean --version` o `lake --version`) pueden disparar una descarga si el `lean-toolchain` del proyecto no está instalado. Comprueba primero `Get-Command lean,lake,elan` (o `command -v`) y `elan toolchain list`.
- **Preparación previa y prueba de humo (*smoke test*):** Instala `elan`, la toolchain fijada y la caché de Mathlib antes de iniciar ciclos autónomos de prueba, y verifica el entorno desde la raíz del proyecto con:

```powershell
lake env lean Smoke.lean
```

---

## Inicio rápido e instalación

### 1. Instalación guiada en Windows (recomendada desde el repositorio o código fuente de la release)

`scripts/setup-windows.ps1` ejecuta primero un preflight de solo lectura, anuncia cada escritura o descarga antes de realizarla, instala `sotero/` en la ruta global del agente elegido y opcionalmente prepara `elan`, Lean `v4.36.0`, la caché de Mathlib (sin modificar `lake-manifest.json`) y `Smoke.lean`.

```powershell
# Skill + verificación Lean/Mathlib del piloto para Codex CLI (~/.agents/skills/sotero)
.\scripts\setup-windows.ps1 -Agent Codex -WithLean

# Skill + verificación Lean/Mathlib del piloto para Antigravity CLI (~/.gemini/config/skills/sotero)
.\scripts\setup-windows.ps1 -Agent Antigravity -WithLean

# Instalar la skill para ambos agentes (omite -WithLean para instalar solo la skill)
.\scripts\setup-windows.ps1 -Agent Both -WithLean
```

### 2. Instalación manual desde el ZIP de la release (Windows, macOS y Linux)

Descarga `sotero-v1.0.0.zip` y `sotero-v1.0.0.zip.sha256` desde [GitHub Releases](https://github.com/rcardosob/sotero/releases), comprueba la suma SHA-256 y copia la carpeta `sotero/` al directorio de skills de tu agente (`sotero/SKILL.md`).

**Windows (PowerShell):**

```powershell
Get-FileHash -LiteralPath '.\sotero-v1.0.0.zip' -Algorithm SHA256
Get-Content -LiteralPath '.\sotero-v1.0.0.zip.sha256'

$extractDir = Join-Path ([System.IO.Path]::GetTempPath()) ('sotero-' + [guid]::NewGuid())
Expand-Archive -LiteralPath '.\sotero-v1.0.0.zip' -DestinationPath $extractDir -ErrorAction Stop
# Codex (y compartida): $HOME\.agents\skills\sotero
# Antigravity global:   $HOME\.gemini\config\skills\sotero
$destDir = Join-Path $HOME '.agents\skills\sotero'
if (Test-Path -LiteralPath $destDir) { throw "Ya existe una instalación en $destDir" }
New-Item -ItemType Directory -Path (Split-Path $destDir -Parent) -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $extractDir 'sotero') -Destination $destDir -Recurse -ErrorAction Stop
Remove-Item -LiteralPath $extractDir -Recurse -Force
```

**macOS / Linux (`bash`):**

```bash
# Verifica el hash (en macOS usa `shasum -a 256 -c`)
sha256sum -c sotero-v1.0.0.zip.sha256

tmp_dir="$(mktemp -d)"
unzip -q sotero-v1.0.0.zip -d "$tmp_dir"
# Codex global: ~/.agents/skills/sotero | Antigravity global: ~/.gemini/config/skills/sotero
dest_dir="$HOME/.agents/skills/sotero"
mkdir -p "$(dirname "$dest_dir")"
cp -R "$tmp_dir/sotero" "$dest_dir"
rm -rf "$tmp_dir"
```

### 3. Instalación con GitHub CLI (`gh skill install`, vista previa en `gh 2.96.0`)

GitHub CLI `2.96.0` incluye `gh skill install` (en vista previa). Como Sotero reside en `sotero/SKILL.md` en lugar de `skills/sotero/SKILL.md`, indica la ruta exacta de la skill y la versión fijada:

```powershell
# Fijado al tag v1.0.0 (usa --agent antigravity-cli para Antigravity)
gh skill install rcardosob/sotero sotero/SKILL.md --pin v1.0.0 --agent codex --scope user
```

Desde un clon local también se verificó `gh skill install . sotero --from-local --agent codex --scope user` (`EXIT=0`). Si tu versión de `gh` no admite `gh skill` o falla en tu entorno, usa el método directo del ZIP anterior.

### Actualización y reversión (*rollback*)

Antes de reemplazar una instalación existente, muévela a un respaldo (`Move-Item $destDir "$destDir.bak-<marca>"`), copia la nueva versión y comprueba los hashes SHA-256. Para revertir, restaura el respaldo o reinstala el ZIP anterior. Guía completa en [docs/FME_Instalacion_y_Pruebas_Windows.md](docs/FME_Instalacion_y_Pruebas_Windows.md).

---

## Ejemplo breve de uso y ubicación del piloto

Invoca Sotero explícitamente (`$sotero` en Codex o `/sotero` en `agy`) o solicita formalizar y demostrar propiedades en Lean 4:

1. **Conceptualizar y especificar:** Acordar dominios, casos límite y obligaciones en lenguaje natural.
2. **Modelar y aprobar:** Revisar variables, cuantificadores, unidades, hipótesis, no vacuidad y límites de autonomía (intentos, tiempo total y tiempo por comando) antes de escribir código Lean.
3. **Formalizar y verificar:** Mapear cada obligación a declaraciones Lean calificadas, conservar una verificación independiente de tipos y definiciones (`WeightedIndex/Specification.lean`), iterar dentro del presupuesto y auditar axiomas (`#print axioms`, política predeterminada: `propext`, `Classical.choice`, `Quot.sound`).

El piloto verificado se encuentra en [`examples/weighted-index/`](examples/weighted-index/) (especificación en [docs/FME_Piloto_Indice_Ponderado.md](docs/FME_Piloto_Indice_Ponderado.md); evidencia completa en [docs/FME_Validacion_v1.0.0.md](docs/FME_Validacion_v1.0.0.md)):

```powershell
cd examples/weighted-index
lake env lean Smoke.lean
lake build
lake env lean WeightedIndex/Audit.lean
```

Certifica las obligaciones **P1–P5** (cotas, monotonía no estricta y caracterización de extremos `0` y `1`) y **W1** (testigos de admisibilidad y no vacuidad), junto con controles negativos aislados en `cases/N1.lean`–`N5Definition.lean` (refutación por contraejemplo, premisas incompatibles, `sorryAx` transitivo, axioma no permitido y deriva de enunciado o definición).

---

## Matriz de compatibilidad verificada

| Agente / Plataforma | Versión probada | Descubrimiento y flujo | Ejecución en Lean | Estado y notas |
| --- | --- | --- | --- | --- |
| Codex CLI (Windows x64) | `0.174.0` | Verificado (proyecto y `~/.agents/skills/sotero/`) | Verificado (`Smoke.lean`, `Audit.lean`, `EXIT=0`) | **Verificado.** Si la sesión aísla el `PATH` del usuario, hereda el entorno o usa rutas explícitas. |
| Antigravity CLI `agy` (Windows x64) | `1.5.26` | Verificado (proyecto `.agents/skills/` con `.git`, `~/.gemini/config/skills/sotero/` y `~/.agents/skills/sotero/`) | Verificado (`Smoke.lean`, `Audit.lean`, `EXIT=0`) | **Verificado.** Bajo el sandbox estándar en Windows, `%USERPROFILE%\.elan` exige autorización fuera del sandbox; en modo headless `-p` requiere `permissions.allow` o `--dangerously-skip-permissions`. |
| macOS `x86_64` | `v0.1.0-alpha` | Parcial (validación estructural y preflight de solo lectura) | No ejecutado | **Parcial** (sin Lean instalado en la prueba inicial). |
| Ubuntu Linux | `ubuntu-latest` | — | Definido en [`.github/workflows/verify.yml`](.github/workflows/verify.yml) | **CI definido** (pruebas interactivas de agente pendientes). |
| Otros agentes Agent Skills | — | No ejecutado | No ejecutado | **No verificado.** Consulta el autodiagnóstico en [docs/FME_Instalacion_y_Pruebas_Windows.md](docs/FME_Instalacion_y_Pruebas_Windows.md). |

---

## Alcance y límites de lo que certifica Lean

- **Qué certifica Lean:** La validez deductiva de los enunciados formalizados bajo las definiciones declaradas, hipótesis explícitas y axiomas auditados (`propext`, `Classical.choice`, `Quot.sound`), sin `sorryAx` ni `native_decide`.
- **Qué NO certifica Lean:** Que el modelo matemático represente fielmente los datos o la intención real (la aprobación humana es obligatoria), la validación empírica ni la equivalencia con una implementación externa en punto flotante sin evidencia adicional de correspondencia y precisión numérica.

---

## Licencia

Distribuido bajo la [Licencia MIT](LICENSE).
