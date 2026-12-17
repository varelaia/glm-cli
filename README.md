<p align="center"><img src="assets/banner.svg" alt="glm-cli — Varela Insights" width="100%"></p>
<p align="center">
  <img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fkessel.varelainsights.com%2Fbadge%2Fglm.json&style=flat-square" alt="Installs">
  <img src="https://img.shields.io/badge/plataformas-Linux%20%C2%B7%20macOS%20%C2%B7%20Windows-0a0e1a?style=flat-square" alt="Plataformas">
  <img src="https://img.shields.io/badge/license-MIT-22c55e?style=flat-square" alt="MIT">
  <a href="https://www.varelainsights.com/"><img src="https://img.shields.io/badge/by-Varela%20Insights-6aa0ff?style=flat-square" alt="Varela Insights"></a>
</p>

# glm-cli

> Ejecuta **Claude Code** sobre **los modelos GLM de Z.ai** — un modelo de código fuerte en uso de herramientas — sin tocar tu `claude` por defecto.

`glm`, `glmf` y `glm54` son tres *wrappers* livianos que lanzan el binario real de Claude Code con variables de entorno acotadas a esa única invocación, apuntándolo al endpoint *Anthropic-compatible* de Z.ai. Tu comando `claude` (API Anthropic / plan Max) **nunca se modifica**: no se toca el `settings.json` global, así que ambos mundos coexisten en la misma shell.

| Comando | Modelo | Cuándo |
|---------|-------|--------|
| `glm`   | `glm-5.2[1m]` (ctx 1M, *thinking* ON) | Trabajo duro — debug, multi-paso, uso de herramientas |
| `glmf`  | `glm-5-turbo` (*thinking* OFF) | Tareas rápidas — edits, *lookups*, un solo prompt |
| `glm54` | `glm-5.4` | Perfil 5.4 |
| `claude`| *(sin cambios)* | Tu *default* — Anthropic / Max |

## TL;DR (English)

**glm-cli** runs **Claude Code on Z.ai's GLM models** (flat-rate, 1M-token context) as an alternate backend **without touching your default `claude` setup**: the `glm`, `glm54` and `glmf` shell wrappers point one single invocation at Z.ai's Anthropic-compatible endpoint — your global `settings.json` is never modified, so the Anthropic/Max plan and GLM coexist in the same shell. Install: `curl -fsSL https://kessel.varelainsights.com/glm | bash`. MIT license, maintained by [Varela Insights](https://www.varelainsights.com/) (Monterrey, Mexico).

Los modelos disponibles, cuotas y precios dependen de tu cuenta. Consulta el [plan de Z.ai](https://docs.z.ai/devpack/overview).

## ✅ Plataformas soportadas

**No funciona en todos los sistemas.** Depende de dos cosas: que tu SO corra `bash` + `curl`, y que el **instalador nativo de Claude** (que este script invoca) lo soporte. Matriz real, verificada contra el código de ambos instaladores:

| Sistema | ¿Funciona? | Notas |
|---------|:----------:|-------|
| **Linux** (cualquier distro con bash) | ✅ | Nativo |
| **macOS** | ✅ | bash 3.2 y zsh soportados; detecta tu *shell* y escribe el `rc` correcto |
| **Windows vía WSL** (Ubuntu, etc.) | ✅ | Dentro de WSL es Linux → funciona igual |
| **Windows nativo** (PowerShell / cmd) | ❌ | Este script es bash. Necesitas WSL, o un port a `.ps1`/`.cmd` (no incluido) |
| **Git Bash / MSYS2 / Cygwin** (en Windows) | ❌ | El instalador nativo de Claude **los rechaza**: `Windows is not supported by this script` |

> **¿Usas Windows nativo?** La forma soportada de usar glm-cli es **WSL**. Si lo necesitas en PowerShell nativo (*wrappers* `.cmd`/`.ps1`), abre un issue — es un port separado que no está incluido aquí.

## Requisitos

- **bash** + **curl** (vienen en toda distro Linux y en macOS).
- Una **API key de Z.ai** (ver más abajo).
- Conexión a internet (la 1ª vez se descargan Claude Code y los *wrappers*).

## ⚡ Instalación rápida

**Linux / macOS / WSL** — un solo comando:

```bash
curl -fsSL https://kessel.varelainsights.com/glm | bash
```

> `kessel.varelainsights.com/glm` es un *redirect* 302 al `install.sh` de **este repo** (rama `main`) — nos permite contar instalaciones, que GitHub no expone para archivos raw. El script que ejecutas es exactamente el del repo; si prefieres saltarte el redirect: `curl -fsSL https://raw.githubusercontent.com/varelaia/glm-cli/main/install.sh | bash`.

> **Ojo — `curl | bash` ejecuta un script remoto que no leíste** (el mismo *trade-off* que asume el instalador de Antigravity). Si prefieres auditarlo primero, clona, lee `install.sh` y córrelo:
>
> ```bash
> git clone https://github.com/varelaia/glm-cli
> cd glm-cli && bash install.sh
> ```

El instalador comprueba Claude Code, instala los tres lanzadores en `~/.local/bin`, configura el PATH, registra la clave y verifica una respuesta real con `glm`. El diagnóstico consume una consulta. En CI, `GLM_CLI_NO_VERIFY=1` omite la consulta.

## Elegir el modelo

Ejecuta `glm`, `glmf` o `glm54`. Puedes seleccionar un modelo para una sola sesión con `GLM_MODEL=glm-4.7 glm`. El perfil aplica la selección también a Opus y Sonnet. Para cambiar el modelo rápido de Haiku define `GLM_HAIKU_MODEL`. Los argumentos se pasan a Claude Code. Los permisos habituales se conservan salvo que pases explícitamente otra opción.

## Solución de problemas

- **`Authentication Failed` (type 1000)** — Z.ai requiere `Authorization: Bearer <key>` (la variable `ANTHROPIC_AUTH_TOKEN`), **no** `x-api-key`. Los *wrappers* ya lo hacen; si lo ves, la key falta o está truncada. Revísala en https://z.ai/manage-apikey.
- **`API error · Retrying in Ns`** a mitad de sesión — es el **límite de peticiones por minuto** del plan (HTTP 429), no un bug de configuración. Claude Code hace *backoff* y reintenta solo. Paceá los turnos rápidos, usa `glmf` para lo liviano, o sube de plan.
- **`glm: command not found`** tras instalar — `~/.local/bin` no está en el `PATH` de la *shell* actual. Corre `source ~/.bashrc` (o abre una terminal nueva). En macOS con zsh, asegúrate de que esté en `~/.zshrc`.
- **Aviso de formato de key** — las keys de Z.ai son `32 chars hex` + `.` + `sufijo`. Si el instalador avisa que se ve mal, probablemente copiaste solo una parte.
- **`Windows is not supported by this script`** — estás en Git Bash / MSYS / Cygwin; el instalador nativo de Claude los rechaza. Usá **WSL** (o Linux/macOS).
- **Claude Code no instala** — el instalador nativo puede reportar regiones no soportadas; revisa https://www.anthropic.com/supported-countries.

## Rollback

```bash
rm -f ~/.zai_api_key ~/.local/bin/glm ~/.local/bin/glmf ~/.local/bin/glm54
```

Eso es todo — no hay estado global que deshacer.

## Tests

La lógica de PATH y la instalación están testeadas:

- `tests/test_path_idempotency.sh` — *unit*: 6 casos (no duplica la línea PATH existente en forma `$HOME` o expandida; persiste aunque el PATH esté cargado solo en la sesión).
- `tests/e2e_one_liner.sh` — *E2E*: corre el `install.sh` aislado en un `HOME` temporal, verificando que los *wrappers* se instalan y tu `.bashrc` real no se toca.

Correrlos: `bash tests/test_path_idempotency.sh && bash tests/e2e_one_liner.sh`

## Por qué

Dos razones para llegar a esto:

1. **Diversidad de modelos / costo.** GLM ofrece modelos de código fuertes a tarifa mensual plana, complementando una suscripción Claude Max. Usa `GLM_MODEL` para elegir otro modelo disponible en tu cuenta.
2. **Soberanía sobre el ruteo.** Decidís por invocación qué *backend* corre, desde el mismo UX de Claude Code (*skills*, *slash commands*, *agents*, *MCP* se heredan sin cambios — son plomería del *harness*, modelo-agnóstica).

## 🧭 GLM con disciplina

GLM no es "mejor que Claude Opus" — es una opción sólida a tarifa plana. La diferencia operativa: modelos como Opus aplican la disciplina metodológica (leer manuales antes de operar, premortem antes de deployar, refutar claims heredados) *por tendencia*; GLM la aplica *por regla*. Por eso conviene acompañar `glm-cli` con una metodología explícita — por ejemplo la skill [`metodologia-terminal-macos`](https://github.com/varelaia/metodologia-terminal-macos) (CPMAI + Premortem Gates + gate de arranque + `/refutar`). Sin disciplina, el modelo da igual; con disciplina, GLM rinde al nivel de la tarea.

> **El patrón concreto a vigilar** — en uso intensivo, GLM-5.2 muestra sesgo hacia la acción: *lanza* (corre tools, propone un plan, ejecuta) **antes de confirmar que entendió el request**, sobre todo si es ambiguo. No es un defecto; es disposición. El antídoto eficaz **no** es una regla más en `CLAUDE.md` (el modelo muta alrededor de ella); es **estructura**: pedir confirmación explícita antes de acciones irreversibles y, si lo quieres, un hook `PreToolUse` que exija texto antes del primer lote de tools. Jerarquía honesta: **estructura > regla**.

## 📚 Fuentes oficiales

Lo técnico de este README se cruzó contra la doc oficial de Z.ai (jul-2026), no de memoria:

- **Plan GLM Coding** — modelos incluidos, cuotas 5 h/semanales, MCPs, factor 15-30× → [docs.z.ai/devpack/overview](https://docs.z.ai/devpack/overview)
- **Config oficial de Claude Code** (`glm-4.5-air` como haiku; método editando `settings.json`) → [docs.z.ai/scenario-example/develop-tools/claude](https://docs.z.ai/scenario-example/develop-tools/claude)
- **Endpoint Anthropic-compatible** `/api/anthropic` → [docs.z.ai/devpack/faq](https://docs.z.ai/devpack/faq)
- **`glm-5.2[1m]`** = id oficial para 1M de contexto en Claude Code → [z.ai/blog/glm-5.2](https://z.ai/blog/glm-5.2)
- **Precios pay-per-token** (catálogo API fuera del plan) → [docs.z.ai/guides/overview/pricing](https://docs.z.ai/guides/overview/pricing)

> ¿Por qué no usar el endpoint del [quick-start](https://docs.z.ai/guides/overview/quick-start)? Esa guía muestra el endpoint **OpenAI-compatible** (`/api/paas/v4`). glm-cli usa el **Anthropic-compatible** (`/api/anthropic`) porque **Claude Code habla el protocolo de Anthropic**, no el de OpenAI — la misma razón por la que Z.ai publica ambos.

## Licencia

MIT — ver [LICENSE](LICENSE).
