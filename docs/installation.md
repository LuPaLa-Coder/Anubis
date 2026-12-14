# Anubis Agent Suite — Installation Guide

Covers all six agents: `Anubis`, `Anubis-devops`, `Anubis-Arch`,
`Anubis-Runtime`, `Anubis-GreenOps`, `Anubis-StateSpace`, plus the `anubis-sdd-workflow` skill.

## Which method for which tool

| Tool | Method | Includes SDD skill |
|------|--------|--------------------|
| Claude Code | Plugin | yes |
| Copilot CLI | Plugin | yes |
| OpenCode | `install.sh` | yes |
| Cursor, Windsurf, Codex | `install.sh` | no |

`install.sh` does **not** touch Claude Code or Copilot CLI: they have native
plugin support, and mixing the two gives duplicate agents.

## Prerequisites

- One of: **Claude Code**, **Copilot CLI**, **OpenCode**, **Cursor**, **Windsurf**, **OpenAI Codex**
- **Git** for cloning the repository (only for local checkouts)
- **.NET 8+ SDK** (optional, only if you want to validate samples locally)

## Plugin — Claude Code and Copilot CLI

The repository doubles as a plugin marketplace
(`.claude-plugin/marketplace.json` → `plugin/`). The plugin installs all 5
agents plus the `anubis-sdd-workflow` skill at once (no per-agent filter).

Claude Code:

```
/plugin marketplace add LuPaLa-Coder/anubis
/plugin install anubis@anubis-marketplace
```

Copilot CLI:

```bash
copilot plugin marketplace add LuPaLa-Coder/anubis
copilot plugin install anubis@anubis-marketplace
```

Test a local checkout before pushing (Claude Code):

```bash
claude --plugin-dir ./plugin
```

The plugin's `agents/*.md` and `skills/` are generated from the root
`Anubis*.md` files by `scripts/build-plugin.sh`; re-run it after editing a root
agent file or `references/` / `schemas/` / `examples/`.

## Script — OpenCode, Cursor, Windsurf, Codex

```bash
curl -fsSL https://raw.githubusercontent.com/LuPaLa-Coder/anubis/main/install.sh | bash
```

Installs in every detected tool. Selective install:

```bash
U=https://raw.githubusercontent.com/LuPaLa-Coder/anubis/main/install.sh

# One tool only (opencode | cursor | windsurf | codex)
curl -fsSL $U | bash -s -- --agent opencode

# One agent of the suite (anubis | devops | arch | runtime | greenops | statespace)
curl -fsSL $U | bash -s -- --suite arch

# Only the SDD skill (OpenCode)
curl -fsSL $U | bash -s -- --suite sdd

# Back up existing files before overwriting
curl -fsSL $U | bash -s -- --backup

# Remove everything installed by the script
curl -fsSL $U | bash -s -- --uninstall
```

From a checkout use `./install.sh` with the same options; `--dest DIR`
installs into an arbitrary directory (testing / automation).

### What gets installed

| Tool | Agents | Runtime package (`references/` `schemas/` `examples/`) | SDD skill |
|------|--------|-----------------------------------------------------|-----------|
| OpenCode | `~/.config/opencode/agents/anubis*.md` | `~/.config/opencode/anubis/` | `~/.config/opencode/skills/anubis-sdd-workflow/` |
| Cursor | `~/.cursor/agents/` | next to the agents | — |
| Windsurf | `~/.windsurf/agents/` | next to the agents | — |
| Codex | `~/.codex/agents/` | next to the agents | — |

OpenCode loads every `.md` under `agents/` recursively, so the runtime
package lives in a sibling folder and the paths inside the installed agents are
rewritten to point there. Do not copy `references/` into `agents/` by hand: each
file would be registered as an agent.

The installer verifies that agent files and all required runtime files exist
and fails if any is missing. Re-running it is safe (idempotent). Cursor,
Windsurf and Codex are detected only if their config directory exists
(`~/.cursor/agents`, `~/.windsurf/agents`, `~/.codex`).

## Verify

```bash
# Claude Code
claude plugin list | grep anubis

# Copilot CLI
copilot plugin list | grep anubis

# OpenCode
ls ~/.config/opencode/agents | grep anubis
ls ~/.config/opencode/skills/anubis-sdd-workflow
```

Quick test:

```bash
claude -p "Use Anubis to review this C# code: ..."   # Claude Code (agent: anubis:Anubis)
opencode --agent anubis                              # OpenCode
```

## Migrating from an older script install

Versions before 1.3.1 installed agents into `~/.claude/agents/` and
`~/.copilot/agents/` (`Anubis.*.md`, `references/`, `schemas/`, `examples/`,
`.anubis-package`). If you now use the plugin, remove those files, otherwise
every agent shows up twice. OpenCode: run `./install.sh --uninstall --agent opencode`
then `./install.sh --agent opencode`; the uninstall also cleans the old
`agents/references/` location.

## Troubleshooting

### Agent not appearing

1. Plugin: `claude plugin list` / `copilot plugin list` must show `anubis@anubis-marketplace` enabled.
2. Script: the file must exist in the tool's agents directory.
3. Restart the coding tool.

### Duplicate agents

An old script install coexists with the plugin — see *Migrating* above.

### `references/...` listed as agents (OpenCode)

An older install left the runtime package inside `agents/`. Uninstall and reinstall as above.

### Agent loads but responds slowly

- First invocation may load model weights; subsequent runs are faster
- Check internet connectivity

## Next Steps

- Read [`usage.md`](usage.md) to understand the workflow
- Check [`examples.md`](examples.md) for real-world scenarios

## Support

If you encounter issues:
1. Open a [GitHub Issue](https://github.com/LuPaLa-Coder/anubis/issues)
2. Check that your coding agent is properly installed
