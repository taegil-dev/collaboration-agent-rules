[CmdletBinding()]

param(
    [Parameter(Position = 0)][string]$Target = '.',
    [switch]$Force,
    [string]$Owner = $(if ($env:COLLABORATION_RULES_OWNER) { $env:COLLABORATION_RULES_OWNER } else { "taegil-dev" }),
    [string]$Ref = $(if ($env:COLLABORATION_RULES_REF) { $env:COLLABORATION_RULES_REF } else { "main" })
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Target -PathType Container)) {
    throw "Target directory does not exist: $Target"
}

$targetRoot = (Resolve-Path -LiteralPath $Target).Path

if ($Owner -eq 'USERNAME' -or $Owner -notmatch '^[A-Za-z0-9-]+$') { throw 'Set GitHub owner in the script or use -Owner OWNER.' }
if ($Ref -notmatch '^[A-Za-z0-9._/-]+$' -or $Ref.Contains('..')) { throw 'Invalid ref.' }

$temp = Join-Path ([IO.Path]::GetTempPath()) ('collaboration-rules-' + [guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($temp) | Out-Null

try {
    $zip = Join-Path $temp 'rules.zip'
    $extract = Join-Path $temp 'extracted'

    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/$Owner/collaboration-agent-rules/archive/$Ref.zip" -OutFile $zip
    Expand-Archive -LiteralPath $zip -DestinationPath $extract

    $roots = @(Get-ChildItem -LiteralPath $extract -Force)
    if ($roots.Count -ne 1 -or -not $roots[0].PSIsContainer) { throw 'Unexpected archive layout.' }

    $source = $roots[0].FullName
    if (Get-ChildItem -LiteralPath $source -Recurse -Force | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint } | Select-Object -First 1) { throw 'Archive contains links.' }
    foreach ($name in @('AGENTS.md', 'CLAUDE.md', '.agents')) {
        if (-not (Test-Path -LiteralPath (Join-Path $source $name))) { throw "Missing source: $name" }
    }

    $state = @{ Installed = 0; Skipped = 0; Backed = 0; Backup = $null }
    function Install-Rule([string]$Relative) {
        $src = Join-Path $source $Relative
        $dst = Join-Path $targetRoot $Relative
        $current = $targetRoot

        foreach ($part in ($Relative -split '/')) {
            $current = Join-Path $current $part
            $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
            if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Unsafe link: $current" }
        }

        if (Test-Path -LiteralPath $dst) {
            if (-not (Test-Path -LiteralPath $dst -PathType Leaf)) { throw "Not a file: $dst" }

            $same = (Get-FileHash -LiteralPath $src).Hash -eq (Get-FileHash -LiteralPath $dst).Hash
            if ($same -or -not $Force -or $Relative -match '^\.agents/(sessions|art|project)/') {
                $state.Skipped++; Write-Host "Skipped: $Relative"; return
            }

            if (-not $state.Backup) {
                $state.Backup = Join-Path $targetRoot ('.agent-rules-backup.' + [guid]::NewGuid().ToString('N'))
            }

            $backupFile = Join-Path $state.Backup $Relative
            [IO.Directory]::CreateDirectory((Split-Path -Parent $backupFile)) | Out-Null
            Copy-Item -LiteralPath $dst -Destination $backupFile
            $state.Backed++
        }

        [IO.Directory]::CreateDirectory((Split-Path -Parent $dst)) | Out-Null
        Copy-Item -LiteralPath $src -Destination $dst -Force
        $state.Installed++; Write-Host "Installed: $Relative"
    }
    Install-Rule 'AGENTS.md'
    Install-Rule 'CLAUDE.md'

    Get-ChildItem -LiteralPath (Join-Path $source '.agents') -Recurse -File -Force | ForEach-Object {
        if ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) { return }
        $relative = $_.FullName.Substring($source.Length + 1).Replace('\', '/')
        if ($relative -ne '.agents/sessions/.gitignore' -and $relative -match '^\.agents/(sessions|cache|logs|tmp)/') { return }
        Install-Rule $relative
    }

    Write-Host "`nTarget: $targetRoot"
    Write-Host "Installed: $($state.Installed) | Skipped: $($state.Skipped) | Backed up: $($state.Backed)"
    if ($state.Backup) { Write-Host "Backup: $($state.Backup)" }
}

finally {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
