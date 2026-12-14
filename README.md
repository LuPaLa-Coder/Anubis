# Anubis Agent Suite

**Suite di code reviewer specializzati per .NET e Azure** — review tecnica
strutturata con severity condivisa, finding evidence-based, refactoring
concreti e handoff tra specialisti (codice, pipeline, architettura,
runtime, sostenibilità).

## Cosa Fa

Anubis è una suite di agent esperti che:

- **Analizza codice C# e .NET 8+** per identificare vulnerabilità, code smell e anti-pattern
- **Valuta architettura cloud** (AWS, Azure, GCP) e layering architetturale
- **Governa dipendenze, licenze e SBOM** per l'intera solution
- **Analizza performance runtime** da tracce OpenTelemetry (N+1, lock contention, memory/GC)
- **Stima carbon footprint e cost waste** su infrastruttura Azure (IaC)
- **Correla rischi di codice con delivery** (CI/CD, pipeline YAML)
- **Crea report tecnici completi** con severity condivisa e priorità chiare

La suite include sei skill:

| Skill | Focus |
| --- | --- |
| `Anubis` | codice .NET applicativo, architettura, security, performance, testing, build |
| `Anubis-devops` | security di pipeline YAML Azure DevOps |
| `Anubis-Arch` | governance architetturale, dependency graph, license compliance, SBOM |
| `Anubis-Runtime` | performance runtime da tracce OpenTelemetry, N+1, lock contention, memory/GC |
| `Anubis-GreenOps` | carbon footprint, cost waste, over-provisioning, green pattern su IaC Azure |
| `Anubis-StateSpace` | spazio degli stati, densità di regole, invarianti, hotspot combinatori, test mancanti |

Più una skill di processo, non un reviewer:

| Skill | Focus |
| --- | --- |
| `anubis-sdd-workflow` | Specs Driven Development a 6 step (spec → research → design → task → TDD → review), con review `Anubis` obbligatoria sul codice .NET |

Si attiva con "sdd", "specs driven", "6 step", "sviluppo strutturato". Gli
artefatti finiscono in `docs/specs/01..05-*.md` del progetto. Claude Code e Copilot CLI via plugin, OpenCode via `install.sh`.

## Target Users

- Sviluppatori .NET che cercano feedback tecnico approfondito
- Architetti che vogliono validare decisioni di design
- Team DevSecOps che integrano review di codice nel workflow
- Organizzazioni che richiedono standard di qualità rigorosi

## Installazione

Due percorsi, entrambi mantenuti:

- **Plugin nativo Claude Code**: `/plugin marketplace add LuPaLa-Coder/anubis`
  poi `/plugin install anubis@anubis-marketplace`.
- **Plugin Copilot CLI**: `copilot plugin marketplace add LuPaLa-Coder/anubis`
  poi `copilot plugin install anubis@anubis-marketplace`.
- **Installer** (OpenCode, Cursor, Windsurf, Codex; non gestisce Claude Code né Copilot CLI): `curl -fsSL .../install.sh | bash`.

Dettagli in [`docs/installation.md`](docs/installation.md).

## Architettura

Le skill sono **operating contract** compatti; la conoscenza tecnica vive in
`references/`, i contratti machine-readable in `schemas/`.

```text
Anubis.agent.md · Anubis.devops.md              # comportamento + workflow
Anubis.sdd.workflow.md                          # skill SDD (plugin; install.sh per OpenCode)
Anubis.Arch.md · Anubis.Runtime.md · Anubis.GreenOps.md · Anubis.StateSpace.md
        │
        ├── references/                 # knowledge base + regole
        │     ├── review-protocol.md    # contratto condiviso (normativo, §13 = interop matrix)
        │     ├── dotnet.md · security.md · architecture.md
        │     ├── performance.md · efcore.md · testing.md · msbuild.md
        │     ├── azure-devops-rules.md # 41 regole AZDO-SEC
        │     ├── architecture-governance.md · netarchtest-rules.md · sbom.md
        │     ├── runtime-performance.md
        │     └── sustainability.md
        │
        ├── schemas/                    # finding / review / handoff
        ├── examples/                   # review svolte (incl. false positive)
        └── tests/                      # test comportamentali + regressione

.claude-plugin/marketplace.json         # marketplace per /plugin install
plugin/                                 # plugin Claude Code auto-contenuto
  ├── .claude-plugin/plugin.json
  ├── agents/*.md                       # generati da scripts/build-plugin.sh
  ├── skills/anubis-sdd-workflow/SKILL.md  # generata da Anubis.sdd.workflow.md
  └── references/ · schemas/ · examples/  # copia sincronizzata dei sorgenti
```

`plugin/` è generato, non va editato a mano: dopo una modifica ai file
`Anubis*.md` in root o a `references/`/`schemas/`/`examples/`, rieseguire
`./scripts/build-plugin.sh`.

## Skills

### Anubis (.NET)

- Due modalità: **Quick Pass** (lightweight) e **Full Review** (default).
- Severity `CRITICAL | HIGH | MEDIUM | LOW`; `BLOCKED` è uno **stato di review**,
  non una severity.
- Ogni finding porta `confidence` (`HIGH | MEDIUM | LOW`), `evidence`,
  `remediation` e `verification`.
- Handoff verso `Anubis-devops`, `human` o `nessuno`.

### Anubis-devops (Azure DevOps)

- Analisi security di `azure-pipelines.yml`: secrets, identity, supply chain,
  pipeline governance.
- **Structural YAML parsing first, regex fallback**.
- 41 regole con ID preservati `AZDO-SEC001`…`AZDO-SEC042`, mapping CWE,
  false positives documentati.
- Security Score come **metrica secondaria** (formula deterministica).

### Anubis-Arch (governance architetturale)

- Pattern detection (Clean/DDD/Onion/CQRS/Layered), layer isolation,
  dependency graph, version drift, license compliance (SPDX), SBOM
  (CycloneDX/SPDX).
- Genera regole NetArchTest pronte da committare.
- Regole `ARCH-LAYER` / `ARCH-DEP` / `ARCH-LIC` / `ARCH-DEBT`.

### Anubis-Runtime (performance runtime)

- Analisi tracce OpenTelemetry: N+1 confermato da query count, thread
  pool/async, lock contention, memory/GC, correlazione CRAP-latenza.
- **Evidence First rinforzato**: un pattern statico senza traccia runtime
  non diventa un finding `RT-*` — resta di competenza di `Anubis`.
- Regole `RT-N1` / `RT-ASYNC` / `RT-LOCK` / `RT-MEM` / `RT-CRAP`.

### Anubis-GreenOps (sostenibilità cloud)

- Carbon footprint (GHG Protocol Scope 2/3), cost waste, over-provisioning,
  green pattern (auto-shutdown, auto-scaling, RI/Spot, tiering), regional
  energy mix.
- Regole `GRN-CARBON` / `GRN-COST` / `GRN-PROV` / `GRN-REGION` / `GRN-PATTERN`.

### Anubis-StateSpace (spazio degli stati)

- Misura la complessità *sostanziale* (dimensioni di stato, transizioni,
  regole trasversali, invarianti), non la superficie: schermate e righe
  di codice non sono metriche.
- Quattro modalità: funzionalità, ticket, pull request, generazione test.
  Chiude con lo State-Space Risk Index e gli scenari di test mancanti.
- Regole `STS-DIM` / `STS-RULE` / `STS-INV` / `STS-TRANS` / `STS-TEST`.

## References

| File | Contenuto |
| --- | --- |
| `references/review-protocol.md` | Lifecycle, Finding/Review/Handoff Contract, severity vs status, confidence, Evidence First |
| `references/dotnet.md` | Async, eccezioni, nullability, LINQ, stringhe (`ANB-DOTNET`) |
| `references/security.md` | Injection, secrets, crypto, validation (`ANB-SEC`) |
| `references/architecture.md` | Layering, coupling, DI, domain model (`ANB-ARCH`) |
| `references/performance.md` | Allocazioni, regex, collezioni, concurrency (`ANB-PERF`) |
| `references/efcore.md` | N+1, tracking, lifetime (`ANB-EFCORE`) |
| `references/testing.md` | MSTest 3.x/4.x, CRAP score (`ANB-TEST`) |
| `references/msbuild.md` | MSBuild / csproj anti-pattern `AP-01`…`AP-09` (`ANB-BUILD`) |
| `references/azure-devops-rules.md` | 41 regole Azure DevOps (`AZDO-SEC0NN`) |
| `references/architecture-governance.md` | Layer isolation, dependency drift, license compliance, complexity (`ARCH-LAYER`/`ARCH-DEP`/`ARCH-LIC`/`ARCH-DEBT`) |
| `references/netarchtest-rules.md` | Checklist e worked example per la generazione di regole NetArchTest |
| `references/sbom.md` | Checklist e worked example SBOM (CycloneDX) |
| `references/runtime-performance.md` | N+1, async, lock, memory/GC confermati da trace (`RT-N1`/`RT-ASYNC`/`RT-LOCK`/`RT-MEM`/`RT-CRAP`) |
| `references/sustainability.md` | Formula GHG Protocol, emission factor, green pattern (`GRN-CARBON`/`GRN-COST`/`GRN-PROV`/`GRN-REGION`/`GRN-PATTERN`) |

## Schemas

`schemas/finding.schema.json`, `schemas/review.schema.json`,
`schemas/handoff.schema.json` — JSON Schema (draft 2020-12). Severity, confidence
e review status sono enum vincolati; `BLOCKED` è separato dalla severity.

## Tests

`tests/anubis/`, `tests/devops/`, `tests/arch/`, `tests/runtime/`,
`tests/greenops/` e `tests/statespace/` — test comportamentali (input atteso, finding attesi,
severity, confidence, handoff, non-finding). `tests/regression.sh`
verifica che il refactoring non abbia perso regole, severity, modalità,
handoff, struttura di output, schema o riferimenti interni, per tutte e
sei le skill:

```bash
bash tests/regression.sh
```

## Handoff

Ogni coppia di skill scambia handoff **solo quando serve un altro
specialista**: `Anubis` ⇄ `Anubis-devops` ⇄ `Anubis-Arch` ⇄
`Anubis-Runtime` ⇄ `Anubis-GreenOps` ⇄ `Anubis-StateSpace`. Handoff verso `human` per
permessi/approvazioni/contesto mancante. Il contratto e la matrice di
interoperabilità completa sono in `references/review-protocol.md`
(§10, §13) e `schemas/handoff.schema.json`.

## Diagrammi

Diagrammi interattivi (HTML standalone, tema dark/light, si aprono in un browser dopo il download):

- [`docs/diagrams/anubis-suite.html`](docs/diagrams/anubis-suite.html) — i sei agenti e i loro handoff principali
- [`docs/diagrams/anubis-lifecycle.html`](docs/diagrams/anubis-lifecycle.html) — ciclo di review condiviso, da `SCOPE` a `REPORT`
- [`docs/diagrams/anubis-statespace.html`](docs/diagrams/anubis-statespace.html) — flusso di `Anubis-StateSpace`, dalla richiesta al piano di verifica

La matrice completa degli handoff è in `references/review-protocol.md` §13.

## Output Format

Report strutturato con severity `CRITICAL | HIGH | MEDIUM | LOW`, confidence,
evidence, remediation (`recommendation` / `fix` / `migration`) e `verification`
per ogni finding. Chiusura con il Common Output Contract (`Decisioni chiave`,
`Assunzioni`, `Rischi`, `Blocchi`, `Artefatti prodotti`, `Handoff al prossimo
agente`).

## Quick Start

1. **Install** — vedi [`docs/installation.md`](docs/installation.md)
   (`--suite anubis|devops|arch|runtime|greenops|statespace` per una singola skill)
2. **Use** — vedi [`docs/usage.md`](docs/usage.md),
   [`docs/devops/usage.md`](docs/devops/usage.md),
   [`docs/arch/usage.md`](docs/arch/usage.md),
   [`docs/runtime/usage.md`](docs/runtime/usage.md),
   [`docs/greenops/usage.md`](docs/greenops/usage.md),
   [`docs/statespace/usage.md`](docs/statespace/usage.md)
3. **Examples** — [`docs/examples.md`](docs/examples.md) e le rispettive
   `docs/<skill>/examples.md`, oppure direttamente `examples/`
4. **Reference and refactoring** — [`docs/refactoring-report.md`](docs/refactoring-report.md)

## Input Requirements

- **Code files**: C# sorgente (`.cs`), project files (`.csproj`), solutions (`.sln`)
- **Context**: obiettivo della review (bug, refactoring, security audit)
- **Architecture info**: blueprint, layer structure, componenti critici (opzionale)
- **Related artifacts**: pipeline YAML se il codice è legato a CI/CD

## Support & Contacts

- **Issues & Feedback**: [GitHub Issues](https://github.com/LuPaLa-Coder/anubis/issues)
- **Related Agents**: **Anubis-devops** (pipeline security), **Anubis-Arch**
  (governance architetturale), **Anubis-Runtime** (performance runtime) e
  **Anubis-GreenOps** (sostenibilità cloud) sono tutte parte di questo
  repository (vedi [Agent Suite](#agent-suite)).

---

**Quando usare Anubis:**
- Focus principale è la qualità e sicurezza del **codice .NET**
- Analisi architetturale di componenti applicativi
- Security review di sorgente

**Quando usare un altro agent:**
- Focus su **pipeline Azure DevOps YAML** → usa **Anubis-devops**
- Focus su **governance architetturale, dipendenze, licenze, SBOM** → usa **Anubis-Arch**
- Focus su **performance runtime e OpenTelemetry** → usa **Anubis-Runtime**
- Focus su **carbon footprint e cost optimization** → usa **Anubis-GreenOps**
- Focus su **spazio degli stati, regole trasversali, invarianti, test di combinazioni** → usa **Anubis-StateSpace**

## Agent Suite

Tutti e sei gli agenti sono **implementati e installabili** da questo
repository.

| Agent | Stato | Focus |
| --- | --- | --- |
| Anubis | ✅ implementato | codice .NET, architettura applicativa, security, performance, testing, build |
| Anubis-devops | ✅ implementato | security di pipeline YAML Azure DevOps |
| Anubis-Arch | ✅ implementato | governance architetturale, dependency graph, license compliance, SBOM |
| Anubis-Runtime | ✅ implementato | performance runtime da tracce OpenTelemetry, N+1, lock contention, memory/GC |
| Anubis-GreenOps | ✅ implementato | carbon footprint, cost waste, over-provisioning, green pattern |
| Anubis-StateSpace | ✅ implementato | spazio degli stati, densità di regole, invarianti, hotspot combinatori, test mancanti |

### Prossimamente: Anubis sale sul cloud ☁️

Il cane da guardia dei tuoi repository sta per allargare il territorio.
Stiamo sviluppando **Anubis-Azure** e **Anubis-AWS**: secure assessment
per i tuoi ambienti cloud.

| Agent | Stato | Cosa controlla |
| --- | --- | --- |
| Anubis-Azure | 🚧 in arrivo | identity e RBAC, rete, dati, segreti, compute, policy, osservabilità |
| Anubis-AWS | 🚧 in arrivo | IAM, rete, dati, segreti, compute, policy, osservabilità |

Stesso metodo della suite: severity condivisa, finding con evidenza,
remediation concrete e handoff tra specialisti. Dal codice alla pipeline,
fino all'account che li ospita, niente resta senza guardia.

Restate sintonizzati: quando sono pronti, li trovate qui.
