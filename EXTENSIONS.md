# OFF CLOUD extension pack v2

Seven requested additions plus the active GSD successor. All source snapshots pinned; no Windows/Codex execution has been performed in the hosted chat.

- [obra/superpowers](https://github.com/obra/superpowers/tree/22f0b463e7a5e579904dd6211a520321035526f7) — vendor/superpowers
- [modelcontextprotocol/servers](https://github.com/modelcontextprotocol/servers/tree/b502fd9fc711de7285977396db3b8a732d1c9f64) — vendor/mcp-servers
- [gsd-build/get-shit-done](https://github.com/gsd-build/get-shit-done/tree/bdcaab2c752d9a33a1a1ca9acf3a3c81fb991815) — vendor/get-shit-done
- [karpathy/autoresearch](https://github.com/karpathy/autoresearch/tree/228791fb499afffb54b46200aca536f79142f117) — vendor/autoresearch
- [garrytan/gstack](https://github.com/garrytan/gstack/tree/72eb8c3bb551ef44829173d2a48682c998e66b4e) — vendor/gstack
- [trailofbits/skills](https://github.com/trailofbits/skills/tree/149d7b21f4067765b82e67029730b42d228ef4b4) — vendor/trailofbits-skills
- [bmad-code-org/BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD/tree/6f79ae327c59d65be3ee502c0fd0fd625caa7978) — vendor/bmad-method
- [open-gsd/gsd-core](https://github.com/open-gsd/gsd-core/tree/bbf5e4981cc491d723c72818ecf0da81019dc8ac) — vendor/gsd-core

## Setup

Node.js 24+; Codex CLI 0.137+ recommended for GSD hooks; Git for Windows and Bun 1.4.2+ for gstack; uv and Skills CLI from base setup. Review upstream and scan before installing. Back up local Codex config. Do not publish backups.

```powershell
git pull --ff-only
.\setup-off-cloud.ps1 -Phase Fetch
.\setup-off-cloud.ps1 -Phase Scan
.\setup-extensions.ps1 -Phase Install
.\setup-extensions.ps1 -Phase Verify
```

For fresh installs use start-local-codex.ps1 or the main setup. Extension stage is invoked by main installer. If one stage fails, fix it and rerun that stage under local Codex rather than overriding existing registrations.

| Project | Integration | Acceptance test (not yet run) |
|---|---|---|
| Superpowers | Official Codex /plugins marketplace; manual select, restart | Small test-driven change with failing test first, passing test after |
| Sequential Thinking | Codex MCP via versioned npm package; Windows cmd wrapper | Fresh session calls MCP for a bounded planning task |
| GSD | Archived requested repo retained; active open-gsd/gsd-core installed via npm | gsd-health and a small discuss-plan-execute-verify cycle in disposable repo |
| Autoresearch | Source and program.md retained; no automatic GPU training | On compatible NVIDIA system run uv sync, prepare.py and one train.py baseline; otherwise document unsupported hardware |
| gstack | Upstream setup --host codex; experimental, needs Bun/Git Bash | setup --status and a harmless QA/browser workflow |
| Trail of Bits | Marketplace registration; choose reviewed plugins in Codex | Defensive review of local toy repository; verify findings against source/tests |
| BMAD | Core Tools + Method skills via local pinned source; bmad setup per project | bmad status, create a small plan in disposable project |

For Trail of Bits, begin with differential-review, property-based-testing, insecure-defaults, supply-chain-risk-auditor or static-analysis. Do not blindly enable all 48 marketplace entries, particularly automated GitHub writes, cleanup or hook interception. For Superpowers use the official Codex marketplace (upstream recommended). Marketplace versions may differ from pinned source; record installed version. No paid subscriptions or cloud sync chosen automatically. Gstack cross-model review may need another signed-in agent; Codex support is experimental.

Use one primary planning framework per task: Superpowers for scoped coding, GSD for milestones, BMAD for product-level planning. Use gstack or Trail of Bits for targeted QA/review, and Sequential Thinking for structured task decomposition. Avoid conflicting simultaneous hooks. Autoresearch is not model training for Codex itself: its reference workload trains a small LLM, requiring NVIDIA GPU. On CPU-only systems keep reference source without running training. Any adapted experiment needs finite budgets and independent metrics.

Verification status: source references and repository files can be checked remotely; installer syntax and actual command execution, hooks, MCP calls and functional acceptance remain unverified until local execution. Package registry availability and transitive dependencies not fully locked.
