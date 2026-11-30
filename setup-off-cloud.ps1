[CmdletBinding()]
param(
    [ValidateSet('Fetch','Scan','Install','Verify')][string]$Phase = 'Fetch'
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = $PSScriptRoot
$vendor = Join-Path $root 'vendor'
$manifest = Get-Content (Join-Path $root 'off-cloud.lock.json') -Raw | ConvertFrom-Json
function Run-Native {
    param([string]$Command,[string[]]$Arguments)
    $null = Get-Command $Command -ErrorAction Stop
    # Windows PowerShell 5.1 can wrap native stderr in NativeCommandError
    # when the caller redirects streams. uv writes normal progress to stderr.
    # Limit Continue to this function and still fail on actual native exit codes.
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    & $Command @Arguments
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) { throw "$Command failed (exit $exitCode)" }
}
function Need([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) { throw "Missing prerequisite: $Name. See OFF-CLOUD.md." }
}
function Assert-Sources {
    foreach ($s in $manifest.sources) {
        $path = Join-Path $root $s.path
        if (-not (Test-Path (Join-Path $path '.git'))) { throw "Source missing: $($s.id). Run -Phase Fetch." }
        $head = & git -C $path rev-parse HEAD
        if ($LASTEXITCODE -ne 0 -or $head -ne $s.commit) { throw "Source revision mismatch: $($s.id)" }
        $dirty = & git -C $path status --porcelain --untracked-files=all
        if ($LASTEXITCODE -ne 0 -or $dirty) { throw "Source is modified: $($s.id). Review it before proceeding." }
    }
}
function Package-Spec([string]$Id) {
    $p = Get-Content (Join-Path $vendor "$Id/package.json") -Raw | ConvertFrom-Json
    return "$($p.name)@$($p.version)"
}
Need git
Push-Location $root
try {
    switch ($Phase) {
        'Fetch' {
            Run-Native git @('submodule','update','--init')
            Assert-Sources
            Write-Host 'All pinned source revisions match. No third-party installer was run.'
        }
        'Scan' {
            Assert-Sources
            Need uv
            # Bootstrap scanner from the pinned NVIDIA source; review its code first.
            Run-Native uv @('tool','install','--python','3.13',(Join-Path $vendor 'skillspector'))
            $uvBin = & uv tool dir --bin
            if ($LASTEXITCODE -eq 0 -and $uvBin) { $env:Path = "$uvBin;$env:Path" }
            Need skillspector
            Run-Native skillspector @('--version')
            $reportDir = Join-Path $env:LOCALAPPDATA 'OffCloud\reports'
            New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
            $failed = @()
            foreach ($s in $manifest.sources) {
                $path = Join-Path $root $s.path
                $skills = @(Get-ChildItem -Path $path -Recurse -File -Filter SKILL.md -ErrorAction Stop | Where-Object { $_.FullName -notmatch '[\\/]node_modules[\\/]' })
                $i = 0
                foreach ($skill in $skills) {
                    $i++
                    $report = Join-Path $reportDir "$($s.id)-$i.json"
                    try { Run-Native skillspector @('scan',$skill.DirectoryName,'--no-llm','--format','json','--output',$report) }
                    catch { $failed += "$($s.id): $($skill.FullName)"; Write-Warning $_ }
                }
            }
            Write-Host "Reports: $reportDir. Review findings manually; a static scan is not a safety guarantee."
            if ($failed.Count) { throw ("Scans returned errors or findings: " + ($failed -join '; ')) }
        }
        'Install' {
            Assert-Sources
            foreach ($name in @('npm','npx','uv','codex')) { Need $name }
            if ((Read-Host 'Review the pinned sources and scanner reports first. Type INSTALL to proceed') -cne 'INSTALL') { throw 'Installation cancelled.' }
            $skillsSpec = Package-Spec 'skills'
            Run-Native npm @('install','-g',$skillsSpec,(Package-Spec 'playwright-cli'))
            $npmBin = & npm prefix -g
            if ($LASTEXITCODE -eq 0 -and $npmBin) { $env:Path = "$npmBin;$env:Path" }
            Need skills
            foreach ($id in @('taste-skill','agent-skills','imagegen-skills')) {
                Run-Native skills @('add',(Join-Path $vendor $id),'--skill','*','-a','codex','-g','--copy','-y')
            }
            $find = Join-Path $vendor 'skills/skills/find-skills'
            if (-not (Test-Path (Join-Path $find 'SKILL.md'))) { throw 'find-skills directory not found. Check upstream README.' }
            Run-Native skills @('add',$find,'-a','codex','-g','--copy','-y')
            Need playwright-cli
            Run-Native playwright-cli @('install','--skills=agents','--global')
            Run-Native playwright-cli @('install-browser','chromium')
            Run-Native uv @('tool','install','--python','3.13',(Join-Path $vendor 'skillspector'))
            Run-Native uv @('tool','install',(Join-Path $vendor 'agent-reach'))
            $uvBin = & uv tool dir --bin
            if ($LASTEXITCODE -eq 0 -and $uvBin) { $env:Path = "$uvBin;$env:Path" }
            Need agent-reach
            Run-Native agent-reach @('setup')
            # Ponytail marketplace and Claude-Mem package are official distribution paths.
            # The marketplace can fetch a newer revision than the source snapshot.
            Run-Native codex @('plugin','marketplace','add','DietrichGebert/ponytail')
            Run-Native codex @('plugin','add','ponytail@ponytail')
            Run-Native npx @('--yes',(Package-Spec 'claude-mem'),'install','--setup','browser')
            # ARTEMIS initial setup may require a device, provider and interactive choices.
            Push-Location (Join-Path $vendor 'artemis')
            try {
                Run-Native uv @('sync')
                Run-Native uv @('run','artemis','mcp','--install','codex')
            } finally { Pop-Location }
            Write-Host 'DESIGN.md library is available in vendor/awesome-design-md. Choose a design per project.'
            & (Join-Path $root 'setup-extensions.ps1') -Phase Install
            Write-Host 'Restart Codex. Review /hooks manually, configure ARTEMIS provider/device, and follow OFF-CLOUD.md.'
        }
        'Verify' {
            Assert-Sources
            $failed = @()
            $checks = @(
                @{c='codex'; a=@('--version')},
                @{c='codex'; a=@('mcp','list')},
                @{c='skills'; a=@('list','-g')},
                @{c='playwright-cli'; a=@('--help')},
                @{c='skillspector'; a=@('--version')},
                @{c='agent-reach'; a=@('version')},
                @{c='adb'; a=@('devices','-l')}
            )
            foreach ($check in $checks) {
                try { Need $check.c; Run-Native $check.c $check.a }
                catch { $failed += $check.c; Write-Warning $_ }
            }
            if (Get-Command uv -ErrorAction SilentlyContinue) {
                Push-Location (Join-Path $vendor 'artemis')
                try { Run-Native uv @('run','artemis','doctor') }
                catch { $failed += 'artemis'; Write-Warning $_ }
                finally { Pop-Location }
            } else { $failed += 'uv' }
            if ($failed.Count) { throw ("Checks failed: " + ($failed -join ', ')) }
            & (Join-Path $root 'setup-extensions.ps1') -Phase Verify
            Write-Host 'CLI checks passed. Functional integration tests remain separate; see OFF-CLOUD.md.'
        }
    }
} finally { Pop-Location }
