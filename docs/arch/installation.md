# Anubis-Arch Agent — Installation Guide

Anubis-Arch is part of the Anubis suite and installs with it — see [`../installation.md`](../installation.md) for
prerequisites, install methods and troubleshooting.

Claude Code and Copilot CLI: install the plugin (all agents, no per-agent filter),
see the main guide.

Other tools (OpenCode, Cursor, Windsurf, Codex), only Anubis-Arch:

```bash
./install.sh --suite arch
```

This installs `Anubis.Arch.md` plus the shared runtime package
(`references/`, `schemas/`, `examples/`) required at runtime, including
`references/architecture-governance.md`, `references/netarchtest-rules.md`
and `references/sbom.md`.
