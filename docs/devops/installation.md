# Anubis-devops Agent — Installation Guide

Anubis-devops fa parte della suite Anubis: si installa insieme agli altri agenti, non da solo.

## Prerequisites

- **Azure DevOps account** access (for context only, no credentials needed from you)
- **Git** for cloning the agent repository
- **Azure CLI** (optional, for policy validation)
- Uno tra: **Claude Code**, **Copilot CLI** ([install here](https://github.com/github/copilot-cli)), **OpenCode**, **Cursor**, **Windsurf**, **OpenAI Codex**

## Installation

### Claude Code

```
/plugin marketplace add LuPaLa-Coder/anubis
/plugin install anubis@anubis-marketplace
```

### Copilot CLI

```bash
copilot plugin marketplace add LuPaLa-Coder/anubis
copilot plugin install anubis@anubis-marketplace
```

### OpenCode, Cursor, Windsurf, Codex

```bash
curl -fsSL https://raw.githubusercontent.com/LuPaLa-Coder/anubis/main/install.sh | bash -s -- --suite devops
```

Per un solo agent: aggiungi `--agent opencode` (o `cursor`, `windsurf`, `codex`).

## Verify

```bash
# Claude Code
claude plugin list | grep anubis

# Copilot CLI
copilot plugin list | grep anubis

# OpenCode
ls ~/.config/opencode/agents/anubis-devops.md
```

L'agente compare come `Anubis-devops` (Claude Code: `anubis:Anubis-devops`).

## Troubleshooting

### Agent not appearing

1. Riavvia la sessione del tool dopo l'installazione del plugin.
2. Plugin: `claude plugin list` / `copilot plugin list` deve mostrare `anubis@anubis-marketplace` abilitato.
3. Script: verifica che il file esista nella cartella agents dell'agent scelto.

### Doppioni (stesso agente due volte)

Succede se hai sia il plugin sia una vecchia installazione via `install.sh` in
`~/.claude/agents/` o `~/.copilot/agents/` (`Anubis.*.md`, `references/`, `schemas/`,
`examples/`, `.anubis-package`). Rimuovi i file della vecchia installazione e tieni il plugin.

### Model compatibility

Anubis-devops is model/provider-independent. It requires no specific LLM; use
whichever model your platform exposes. For full audits prefer a reasoning-capable,
large-context model; for targeted quick scans a lightweight model is sufficient.

## Next Steps

- Read [`usage.md`](usage.md) to learn the workflow
- Check [`examples.md`](examples.md) for real pipeline scenarios
- Review [Azure DevOps Security Best Practices](https://learn.microsoft.com/en-us/azure/devops/pipelines/security/)
