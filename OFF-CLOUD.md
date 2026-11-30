# OFF CLOUD — Codex toolchain (Windows)

18 requested upstream projects plus the active GSD successor (19 source pins) are referenced as pinned Git submodules. This commit is a portable bootstrap, **not evidence of installation on a physical Windows PC or in a hosted Codex session**. No secrets or user memory are included. Existing README is untouched.

## Local Codex assisted setup

From the checked-out repository, run `./start-local-codex.ps1` in PowerShell with the official Codex CLI installed and signed in. This starts a local Codex session with normal approvals and a detailed installation and test task. It does not connect a hosted chat to your PC, install a remote-access agent, or grant unrestricted permissions. Review prompts for network access, global configuration, and hooks. In Claude-Mem browser setup choose the provider yourself and avoid paid options unless wanted.

## Install on Windows

Prerequisites: Git, Node.js 24+ (required by Sequential Thinking), uv, Codex CLI, and a signed-in Codex account. Install them through official distributions, open a new PowerShell window and ensure commands resolve. Do not change machine-wide execution policy. For Android, use an authorized test device or emulator and Android platform tools.

```powershell
git clone https://github.com/gorikandgozik-svj/off_cloude.git
cd off_cloude
.\setup-off-cloud.ps1 -Phase Fetch
.\setup-off-cloud.ps1 -Phase Scan
.\setup-off-cloud.ps1 -Phase Install
.\setup-off-cloud.ps1 -Phase Verify
```

Review scanner reports and source code before Install. Static scans do not prove safety; scanning skill folders does not audit all package code or hooks. The scanner itself must be trusted first. The script stops on native command errors. It is not tested on Windows. If uv tools are absent from PATH, run `uv tool update-shell` and reopen the terminal. A failed setup can leave some tools installed; inspect rather than blindly repeat. Existing global skills with the same name may be overwritten by the upstream CLI; back up your agent configuration before running Install. Use an isolated Windows account or VM for initial trials.

## Integration map

- [google/artemis](https://github.com/google/artemis/tree/351ca8422f7b5b54e80a9c1ce03a222e02415b6b) — `vendor/artemis`
- [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill/tree/952435f63acece7d2fcb4b4d3c1786c1c43603e0) — `vendor/taste-skill`
- [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills/tree/5a37a6329fbad3666c3207392a6a7c0110e92efb) — `vendor/agent-skills`
- [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md/tree/fcc70284932276d085f01ef9f83edde90b1258cb) — `vendor/awesome-design-md`
- [Leonxlnx/imagegen-skills](https://github.com/Leonxlnx/imagegen-skills/tree/beb16b0d0f4dae9a6f5cb04ea41e97b93a54ab8e) — `vendor/imagegen-skills`
- [microsoft/playwright-cli](https://github.com/microsoft/playwright-cli/tree/0083b63cac8b784c3fe163785b481c4734edbe26) — `vendor/playwright-cli`
- [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail/tree/ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10) — `vendor/ponytail`
- [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem/tree/a9db4e011bed14673170531e3ab6da488016e58e) — `vendor/claude-mem`
- [Panniantong/Agent-Reach](https://github.com/Panniantong/Agent-Reach/tree/8d9ecc1f5521fe7d223cde782aaa4005695e2671) — `vendor/agent-reach`
- [NVIDIA/SkillSpector](https://github.com/NVIDIA/SkillSpector/tree/aadffa3c4284877924df1b63e559ec3e8318281c) — `vendor/skillspector`
- [vercel-labs/skills](https://github.com/vercel-labs/skills/tree/281623211e5a315d8c60dc08bf5cd911c1d8fd46) — `vendor/skills`

- ARTEMIS: upstream Windows launcher `vendor/artemis/start.bat` can install ADB, scrcpy and other prerequisites and configure the model provider. From its directory use `uv run artemis mcp --generate-config codex` if automated registration fails. Merge TOML rather than replace unrelated config. Do not expose the local service to the internet.
- Taste, Vercel agent skills, imagegen: installed into Codex through Skills CLI; image generation still needs a supported image tool.
- DESIGN.md: reference collection, not an executable; select a file for each project rather than load all design systems at once.
- Playwright: install Chromium and run a browser smoke test against example.com; verify screenshot output and close the session.
- Ponytail: official marketplace plugin. Review and trust lifecycle hooks in Codex /hooks only after inspection. Confirm the plugin is enabled in a fresh session.
- Claude-Mem: official installer with Codex CLI integration. It records agent context; review local retention, provider and cloud settings before enabling hooks. Never commit its database or transcripts. Provider authentication may require user action.
- Agent Reach: local upstream Python package via uv. Setup may prompt for optional connectors; use only authorized accounts and public/authorized data. Do not import browser cookies or secrets into Git.
- SkillSpector: static scan via --no-llm; optional semantic analysis needs a configured model provider. Windows native wheel/policy issues may require WSL.
- Skills: versioned npm CLI and Find Skills. Disable unreviewed automatic skill activation; evaluate requested permissions and code before installing further skills.

## Additional extensions

See [EXTENSIONS.md](EXTENSIONS.md) for the seven requested additions, the active GSD successor, installation commands, routing rules and separate functional tests. The main setup invokes setup-extensions.ps1 after the original toolchain; the extension script can also be run separately for existing installations.

## Functional acceptance tests (not performed yet)

1. Verify source commits, CLI availability and Codex skill inventory.
2. In a fresh Codex thread request a small frontend and confirm the relevant skill is actually invoked, not merely mentioned.
3. Use Playwright to open a public test page, capture a screenshot, and close the browser.
4. Run ARTEMIS doctor and a harmless Settings test on an authorized Android device; verify the screen and trace.
5. Confirm Ponytail hook execution and Claude-Mem retrieval of a deliberately non-sensitive test marker across two sessions; review retention.
6. Ask Agent Reach for a public page and compare its output with the original.
7. Scan a benign sample skill with SkillSpector, then search for a skill using Find Skills without installing it.

## Reproducibility caveats

Git submodule commit IDs are locked in `off-cloud.lock.json`. The npm package versions are read from these source checkouts; published package availability, transitive dependencies, marketplace plugin revision and runtime downloads are not fully pinned. Codex global settings, credentials, Android authorizations and memory data are machine-specific, and intentionally not published. No functional tests or Windows execution were performed by the author of this bootstrap.

## Windows PowerShell troubleshooting

Native commands such as uv report normal progress on stderr. When capturing streams in Windows PowerShell 5.1, the native command wrappers now use local Continue behavior and explicitly check the native exit code. A genuine nonzero exit still fails the stage. Do not interpret a progress message alone as a dependency failure. The scanner is installed without the optional MCP extra because this setup uses the standalone CLI; this also avoids adding an unrelated, unconstrained MCP dependency. If the old uv cache is locked, use a new per-session UV_CACHE_DIR and UV_LINK_MODE=copy. Do not disable antivirus or change system ACLs. This patch has not been executed on the user's Windows machine.
