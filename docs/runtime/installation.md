# Anubis-Runtime Agent — Installation Guide

Anubis-Runtime is part of the Anubis suite and installs with it — see [`../installation.md`](../installation.md) for
prerequisites, install methods and troubleshooting.

Claude Code and Copilot CLI: install the plugin (all agents, no per-agent filter),
see the main guide.

Other tools (OpenCode, Cursor, Windsurf, Codex), only Anubis-Runtime:

```bash
./install.sh --suite runtime
```

This installs `Anubis.Runtime.md` plus the shared runtime package
(`references/`, `schemas/`, `examples/`) required at runtime, including
`references/runtime-performance.md`.
