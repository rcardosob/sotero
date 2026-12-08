# Plan de implementación de Sotero

> Ejecutar por tareas con `superpowers:executing-plans` o `superpowers:subagent-driven-development`, según la modalidad que elija el usuario. Mantener esta lista en `main` y registrar la evidencia de cada cierre.

**Objetivo.** Dejar Sotero instalado como skill global de Codex en esta PC y disponible en GitHub para que otras personas puedan instalarlo y reproducir un ejemplo verificado. Comprobar también la compatibilidad con Antigravity CLI (`agy`).

**Diseño.** Mantener una sola carpeta portable `sotero/` con sus instrucciones y referencias. Mantener el proyecto ejecutable de Lean y las pruebas del piloto en `examples/weighted-index/`. La instalación, los requisitos y la compatibilidad comprobada se documentarán en español e inglés.

**Especificación.** Las decisiones aprobadas se aplican sobre el [diseño FME](../../FME_Skill_Design_Brief_v0.1.md), el [piloto de índice ponderado](../../FME_Piloto_Indice_Ponderado.md) y el [protocolo de Windows](../../FME_Instalacion_y_Pruebas_Windows.md). El [informe alpha](../../FME_Informe_Implementacion_v0.1.0-alpha.md) registra la validación parcial anterior.

## Estado inicial y decisiones

- [x] Confirmar el alcance, el inventario y el destino de publicación.
- [ ] 1. Probar el descubrimiento de la skill y la preparación del entorno.
- [ ] 2. Implementar y verificar el piloto y sus controles en Windows.
- [ ] 3. Instalar globalmente y comprobar el uso real en Codex y `agy`.
- [ ] 4. Redactar la documentación pública y preparar la versión y GitHub Actions.
- [ ] 5. Publicar y reproducir la instalación desde GitHub.

Estado al 8 de diciembre de 2026. El repositorio está en `v0.1.0-alpha` y su remoto es `rcardosob/sotero`, actualmente privado, con `main` como rama predeterminada. La sesión de GitHub CLI tiene permiso de administración y GitHub Actions ya está habilitado. En esta PC, PowerShell resolvió Codex CLI `0.174.0`, `agy` `1.5.25` y GitHub CLI `2.96.0`. La validación funcional y la publicación de la versión estable están pendientes.

Se propone `v1.0.0` como la siguiente versión publicada, conforme al criterio del informe alpha, y MIT como licencia del proyecto. La licencia y el cambio a público se revisan con la entrega concreta antes de publicar. Para el piloto se usará como primera combinación la versión estable `v4.36.0` de Lean y Mathlib.

## Archivos de entrega

| Ruta | Entrega |
| --- | --- |
| `sotero/SKILL.md`, `sotero/references/` y `sotero/assets/` | Instrucciones compartidas, activación y preflight. |
| `examples/weighted-index/` | Proyecto Lake con modelo, pruebas, controles aislados y versiones fijadas. |
| `README.md`, `README.es.md`, `LICENSE`, `CHANGELOG.md` | Inicio rápido bilingüe, requisitos, alcance, licencia e historial. |
| `scripts/setup-windows.ps1` | Preparación guiada del entorno de verificación en Windows. |
| `docs/FME_Instalacion_y_Pruebas_Windows.md` y `docs/FME_Validacion_v1.0.0.md` | Instalación, comandos y evidencia reproducible por obligación y por agente. |
| `.github/workflows/verify.yml` | Validación de la skill, del paquete y del piloto. |
| GitHub Releases | ZIP de la carpeta `sotero/`, suma SHA-256 y notas de versión vinculadas al tag. |

## 1. Descubrimiento y preflight

- [ ] En un proyecto de prueba, registrar la detección inicial. Ampliar `description` para activar Sotero al pedir formalizar un modelo o demostrar o auditar propiedades con Lean. Mantener la invocación por nombre. Comprobar con solicitudes en español e inglés y usar como controles una operación aritmética y una consulta sobre los archivos de este repositorio.
- [ ] Cargar el mismo directorio completo desde `<proyecto>/.agents/skills/sotero/` en sesiones limpias de Codex, comprobar el selector `/skills`, `$sotero` y la selección por una solicitud pertinente. Confirmar que se leen las referencias relevantes y que la aprobación del modelo sigue precediendo a la escritura de Lean.
- [ ] En un entorno de prueba sin Lean disponible, comprobar que el preflight avisa al inicio, deja la verificación pendiente y permite trabajar en la especificación. Comprobar también que un toolchain ausente no desencadena una descarga por solo consultar su versión. Documentar el comportamiento en la guía pública. [Descubrimiento de skills en Codex](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)
- [x] Preparar en esta PC elan `4.5.0`, Lean `4.36.0` y Lake `5.0.0-src+611c117`. Se comprobó el SHA-256 del instalador, el registro de elan en el `PATH` de usuario y la ejecución de una prueba elemental con `Nat`. [Instalación oficial de Lean](https://lean-lang.org/install/manual/)
- [x] Probar Mathlib `v4.36.0` con la revisión `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` en una copia temporal. `lake env lean SoteroSmoke.lean` salió con código 0 y sin diagnósticos usando `import Mathlib.Basic.Real.Basic` y `example : (0 : ℝ) ≤ 1 := zero_le_one`. Lake descargó y extrajo la caché de los 814 módulos necesarios para esta comprobación. [Toolchain de Mathlib v4.36.0](https://raw.githubusercontent.com/leanprover-community/mathlib4/v4.36.0/lean-toolchain)
- [ ] Fijar esa revisión de Mathlib en el manifiesto del piloto. Registrar las descargas y las necesidades iniciales de red y espacio. Ejecutar el `Smoke.lean` del protocolo con `import Mathlib` en el proyecto que usará el agente.

## 2. Piloto verificable

- [ ] Crear `examples/weighted-index/` con `lean-toolchain`, `lakefile.toml`, `lake-manifest.json` y `Smoke.lean`. Añadir `WeightedIndex/Model.lean`, `WeightedIndex/Proofs.lean`, `WeightedIndex/Audit.lean` y la entrada `WeightedIndex.lean`. Conservar por separado la especificación y los tipos esperados, con un mapa de P1 a P5 y W1 a los nombres completos de sus declaraciones Lean. Registrar el alcance de la aprobación para la formalización.
- [ ] Demostrar P1 y P2 (cotas), P3 (monotonía no estricta), P4 y P5 (condiciones de los extremos) y W1 (testigos de admisibilidad y no vacuidad). Ejecutar el objetivo completo con Lake y auditar cada declaración mediante `#print axioms` siguiendo la política existente. Cotejar los tipos y las definiciones con la especificación revisada.
- [ ] Aislar `cases/` del objetivo positivo. Certificar N1 en Lean con un peso cero. Comprobar N2 con premisas incompatibles, N3 con `sorryAx` transitivo, N4 con un axioma no permitido y ambas variantes de N5 con deriva del enunciado o del modelo. Mantener las mismas hipótesis en las refutaciones y registrar el resultado esperado y observado de cada control.
- [ ] Agotar un presupuesto pequeño de prueba y comprobar que la obligación queda sin resolver. Probar el tiempo límite en el ejecutor real con un proceso local que lance un hijo, registrar ambos identificadores y confirmar que ambos terminan. Usar los límites del protocolo como punto de partida para el piloto y registrar los límites efectivos.
- [ ] Reproducir las comprobaciones desde una copia limpia en Windows con el manifiesto fijado. Registrar versión del agente, plataforma, revisiones, comandos, códigos de salida, diagnósticos y evidencia por obligación en `docs/FME_Validacion_v1.0.0.md`. Mantener ese registro como condición para cerrar la fase.

## 3. Uso global y Antigravity CLI

- [ ] Instalar la versión candidata para Codex en `~/.agents/skills/sotero/`. Verificar que se carga desde dos proyectos ajenos al repositorio, sin una copia de proyecto que pueda enmascarar la global. Validar una invocación explícita y una activación por descripción. Desde uno de los proyectos, pedir que compruebe una declaración del piloto y cotejar la evidencia con la obtenida en terminal.
- [ ] Probar `agy` con la misma carpeta, primero como skill de proyecto y luego en `~/.gemini/config/skills/sotero/`. En una sesión nueva comprobar `/sotero`, una solicitud pertinente, la lectura de referencias y la ejecución de una comprobación de Lean con un entorno preparado. Registrar diferencias de permisos, carga y ejecución en la tabla de compatibilidad. [Skills en Antigravity CLI](https://antigravity.google/docs/skills/#antigravity-cli)
- [ ] Documentar las rutas verificadas, cómo actualizar una copia existente y cómo volver a una versión anterior. Para otros agentes compatibles con Agent Skills, indicar cómo probar su propia instalación y marcar su estado según la evidencia. [Especificación de Agent Skills](https://agentskills.io/specification)

## 4. Documentación, versión y GitHub Actions

- [ ] Abrir ambos README con los requisitos. Para instalar la skill basta un agente compatible. Para comprobar pruebas se necesita Lean 4 y, en proyectos como el piloto, Lake y Mathlib compatibles. Explicar la descarga inicial de herramientas y caché, cómo preparar el equipo con antelación y cómo ejecutar un smoke test. Incluir un ejemplo breve de uso, ubicación del piloto, matriz de plataformas verificadas y límites de lo que certifica Lean.
- [ ] Ofrecer desde el inicio una ruta de preparación completa en Windows para quien descarga el código fuente de la release o clona el tag. `scripts/setup-windows.ps1` detectará lo que ya existe y anunciará las descargas antes de hacerlas. El usuario podrá solicitar toda la preparación en una ejecución con `-Agent Codex -WithLean` o seleccionar `Antigravity`. El programa colocará la skill en la ruta global del agente seleccionado, instalará las dependencias fijadas que falten y terminará con un smoke test que importe Mathlib. Comprobar en un entorno limpio y al repetir la preparación con dependencias ya presentes. Añadir una guía equivalente por pasos para las demás plataformas comprobadas.
- [ ] Preparar `LICENSE`, `CHANGELOG.md` e instrucciones equivalentes para instalar el ZIP manualmente o una versión fijada mediante `gh skill install`. Conservar la ruta exacta `sotero/SKILL.md` como origen de instalación. Mostrar comandos basados en las versiones realmente probadas y mantener el ZIP como vía directa si GitHub CLI no admite el comando. [Manual de `gh skill install`](https://cli.github.com/manual/gh_skill_install)
- [ ] Crear el flujo `verify.yml`, con permisos de lectura y sin claves de Codex o `agy`. En Windows y Ubuntu, validar la estructura de la skill y sus enlaces internos, comprobar que el ZIP coincide con la fuente y reproducir el objetivo Lake y la auditoría con las dependencias fijadas. Mantener la prueba interactiva de agentes en el protocolo local. Una vez sincronizado el flujo, inspeccionar los resultados de GitHub Actions y corregir los fallos antes de publicar la release. [Configuración de GitHub Actions](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository)
- [ ] Tras pasar las pruebas funcionales, sincronizar la versión visible en `SKILL.md`, el changelog, los nombres de artefactos y las notas de lanzamiento. Generar el ZIP y el SHA-256 desde el mismo contenido de la revisión de lanzamiento. Instalar el ZIP en un espacio limpio y comprobar que contiene la skill, sus referencias y los archivos necesarios para cumplir la licencia. Actualizar la copia global de esta PC con dicho artefacto.

## 5. Publicación y comprobación pública

- [ ] Revisar la revisión de lanzamiento, el historial y los artefactos antes de cambiar la visibilidad del remoto. Preparar localmente los commits, el tag y la release. El `AGENTS.md` compartido de `Documents` reserva la sincronización del remoto al usuario y prohíbe que el agente ejecute `git push`. La revisión se hará sobre una entrega concreta con los resultados de las pruebas y los artefactos listos.
- [ ] Con la revisión sincronizada y los checks satisfechos, hacer accesible el repositorio y la release asociados al tag. Publicar las notas, el ZIP y el SHA-256. Comprobar el acceso al README y la descarga sin sesión iniciada.
- [ ] Repetir desde un proyecto limpio la instalación a partir de la release pública, comprobar la versión y la invocación y reproducir el piloto desde el tag. Dejar en la tabla de compatibilidad el resultado de Codex, `agy` y cada plataforma ensayada. Guardar los enlaces a la release y las ejecuciones de Actions.

## Responsabilidades

Codex puede preparar y verificar todo en local, escribir el flujo de Actions, revisar sus ejecuciones y preparar la publicación. GitHub Actions ya está habilitado, por lo que no requiere configuración manual para empezar. Las instalaciones globales y descargas pueden requerir el permiso del ejecutor de Windows. La sincronización sigue la regla del `AGENTS.md` compartido, y la publicación se realiza sobre la revisión validada.
