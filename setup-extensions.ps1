[CmdletBinding()]
param([ValidateSet('Install','Verify')][string]$Phase='Verify')
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$root=$PSScriptRoot
$vendor=Join-Path $root 'vendor'
$lock=Get-Content (Join-Path $root 'off-cloud.lock.json') -Raw | ConvertFrom-Json
function Run([string]$Exe,[string[]]$ArgList) {
    if (-not (Get-Command $Exe -ErrorAction SilentlyContinue)) { throw "Missing $Exe" }
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    & $Exe @ArgList
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) { throw "$Exe failed ($exitCode)" }
}
function Spec([string]$Path) {
    $p=Get-Content (Join-Path $vendor $Path) -Raw | ConvertFrom-Json
    return "$($p.name)@$($p.version)"
}
$ids=@('superpowers','mcp-servers','get-shit-done','gsd-core','autoresearch','gstack','trailofbits-skills','bmad-method')
foreach ($s in $lock.sources | Where-Object { $_.id -in $ids }) {
    $p=Join-Path $root $s.path
    $h=& git -C $p rev-parse HEAD
    if ($LASTEXITCODE -ne 0 -or $h -ne $s.commit) { throw "Unverified source: $($s.id). Fetch first." }
}
if ($Phase -eq 'Install') {
    if ((Read-Host 'Review source and scan reports first; type INSTALL to configure extensions') -cne 'INSTALL') { throw 'Cancelled' }
    $nodeMajor=[int](& node -p 'process.versions.node.split(".")[0]')
    if ($LASTEXITCODE -ne 0 -or $nodeMajor -lt 24) { throw 'Sequential Thinking requires Node.js 24+.' }
    $fail=@()
    function Stage([string]$Label,[scriptblock]$Body) {
        try { & $Body; Write-Host "Configured: $Label (functional test pending)" }
        catch { $script:fail+= $Label; Write-Warning "$Label : $_" }
    }
    Stage 'Sequential Thinking MCP' {
        $spec=Spec 'mcp-servers/src/sequentialthinking/package.json'
        # cmd wrapper is recommended upstream for Windows npx.
        Run codex @('mcp','add','sequential-thinking','--','cmd','/c','npx','-y',$spec)
    }
    Stage 'GSD Core' {
        Run npx @('--yes',(Spec 'gsd-core/package.json'),'--codex','--global')
    }
    Stage 'BMad Core Tools and Method skills' {
        foreach ($module in @('core-tools','method')) {
            $p=Join-Path $vendor "bmad-method/skills/$module"
            if (-not (Test-Path $p)) { throw "Missing $p" }
            Run skills @('add',$p,'--skill','*','-a','codex','-g','--copy','-y')
        }
    }
    Stage 'Trail of Bits marketplace registration' {
        Run codex @('plugin','marketplace','add','trailofbits/skills')
    }
    Stage 'gstack experimental Codex integration' {
        # Use a separately reviewed working copy; keep pinned source tree clean.
        $copy=Join-Path $env:LOCALAPPDATA 'OffCloud\gstack'
        if (-not (Test-Path $copy)) {
            Run git @('clone','--no-hardlinks',(Join-Path $vendor 'gstack'),$copy)
        }
        $pin=($lock.sources | Where-Object id -eq 'gstack').commit
        Run git @('-C',$copy,'checkout','--detach',$pin)
        if (-not (Get-Command bun -ErrorAction SilentlyContinue)) { throw 'Install official Bun 1.4.2+ first.' }
        # Explicit Git Bash, not an accidental WSL launcher.
        $gitExe=(Get-Command git.exe -ErrorAction Stop).Source
        $gitRoot=Split-Path (Split-Path $gitExe -Parent) -Parent
        $bash=Join-Path $gitRoot 'bin/bash.exe'
        if (-not (Test-Path $bash)) { throw 'Git for Windows Bash not found; consult upstream Windows instructions.' }
        Push-Location $copy
        try { Run $bash @('./setup','--host','codex') }
        finally { Pop-Location }
    }
    Write-Host 'MANUAL: Install Superpowers from official Codex /plugins marketplace; restart.'
    Write-Host 'MANUAL: Select reviewed Trail of Bits plugins in /plugins (avoid automatically enabling GitHub write or cleanup workflows).'
    Write-Host 'MANUAL: Run bmad setup in a target project; review gstack and GSD hooks before trusting.'
    Write-Host 'Autoresearch source is present. CUDA training is not launched automatically; requires supported NVIDIA GPU and explicit experiment budget.'
    if ($fail.Count) { throw ("Extension setup incomplete: "+($fail -join ', ')) }
} else {
    Run codex @('--version')
    Run codex @('mcp','list')
    Run codex @('plugin','list')
    Run skills @('list','-g')
    Write-Host 'Check sequential-thinking appears in MCP list, inspect all seven extensions in a fresh session. See EXTENSIONS.md for functional tests.'
}
