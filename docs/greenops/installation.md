# Anubis-GreenOps Agent — Installation Guide

Anubis-GreenOps is part of the Anubis suite and installs with it — see [`../installation.md`](../installation.md) for
prerequisites, install methods and troubleshooting.

Claude Code and Copilot CLI: install the plugin (all agents, no per-agent filter),
see the main guide.

Other tools (OpenCode, Cursor, Windsurf, Codex), only Anubis-GreenOps:

```bash
./install.sh --suite greenops
```

This installs `Anubis.GreenOps.md` plus the shared runtime package
(`references/`, `schemas/`, `examples/`) required at runtime, including
`references/sustainability.md`.
