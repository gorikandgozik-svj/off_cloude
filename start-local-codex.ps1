[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Get-Command codex -ErrorAction SilentlyContinue)) {
    throw 'Codex CLI not found. Install the official Codex CLI and sign in, then run this launcher again.'
}
Push-Location $PSScriptRoot
try {
    $task = @'
You are running locally on the user's Windows PC. Install all eighteen requested OFF CLOUD projects plus the active GSD successor into local Codex, following OFF-CLOUD.md, EXTENSIONS.md and off-cloud.lock.json. First inspect the existing setup, paths, permissions, free disk space, prerequisites, and script correctness. Preserve existing configuration and back it up locally, never export secrets. Use setup-off-cloud.ps1 and setup-extensions.ps1 as a starting point, not as proof of success. Install missing prerequisites using official distributions with normal approval. Fetch the pinned sources and verify revisions. Inspect third-party code and scan skills using SkillSpector before enabling them; ask for approval for any security-sensitive changes or hooks. Correct installer failures rather than bypassing protections. Run actual CLI and functional tests, including Playwright and a harmless Android test if an authorized device is available. In Claude-Mem browser setup let the user choose Codex and provider; do not choose paid services or enable cloud sync for them. Do not expose a remote shell, open ports, collect passwords, or disable security controls. Publish only reviewed, portable changes and sanitized test results to off_cloude; never commit local data, tokens, cookies or transcripts. Report real status for every tool and all remaining blockers. Use a new session after installation to verify skills are loaded.
'@
    & codex --ask-for-approval on-request $task
    if ($LASTEXITCODE -ne 0) { throw "Codex exited with code $LASTEXITCODE" }
} finally { Pop-Location }
