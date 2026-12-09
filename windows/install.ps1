# Windows setup: packages, PowerShell profile, linked configs, git and Claude Code.
#
# Agents and builds run in WSL2 on the Linux dotfiles (windows/wsl-agents.ps1);
# this is the thin layer for the Windows side. Safe to re-run.
#
# Usage, from the dotfiles checkout (runs on Windows PowerShell 5.1 or 7):
#   powershell -ExecutionPolicy Bypass -File windows\install.ps1
#
# Asks for one Windows admin approval (UAC) the first time, to turn on Developer
# Mode, make every link and install the command-line tools for all users. Windows
# will not let an elevated process (an SSH login to an admin account, an admin
# terminal) follow a symlink a normal user made: "The path cannot be traversed
# because it contains an untrusted mount point". Links made elevated work at both
# levels, and so do the links winget makes for tools installed machine-wide
# (winget-packages-machine.json); per-user installs would be linked unelevated.

param(
    [switch]$AdminStep,
    # The signed-in user's folders, passed to the elevated step, which may run
    # as another account when a standard user is given admin approval.
    [string]$UserHome,
    [string]$UserDocs,
    [string]$UserLocalAppData
)

$ErrorActionPreference = 'Stop'
$Dotfiles = Split-Path -Parent $PSScriptRoot
$ManagedDir = Join-Path $env:ProgramFiles 'ClaudeCode'
$ManagedSrc = Join-Path $Dotfiles 'claude\managed-settings.json'
$ManagedDest = Join-Path $ManagedDir 'managed-settings.json'
$DevModeKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock'
$MachinePackages = Join-Path $PSScriptRoot 'winget-packages-machine.json'

function Say($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Note($msg) { Write-Host "    $msg" }

function Get-LinkTarget($path) {
    $item = Get-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType) { return (@($item.Target) -join '') }
    return $null
}

# Links $dest to $src. A real file or folder already at $dest is kept beside it
# as <name>.pre-dotfiles, never deleted.
function Link-Item($src, $dest) {
    if ((Get-LinkTarget $dest) -eq $src) { Note "already linked: $dest"; return }
    $item = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($item) {
        if ($item.LinkType) {
            # A link pointing elsewhere: remove the link only, not its target.
            if ($item.PSIsContainer) { cmd /c rmdir "$dest" | Out-Null } else { Remove-Item -LiteralPath $dest -Force }
        } else {
            $aside = "$dest.pre-dotfiles"
            Move-Item -LiteralPath $dest -Destination $aside -Force
            Note "kept the existing one as $aside"
        }
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
    # mklink, since New-Item on PowerShell 5.1 cannot make a file symlink.
    if (Test-Path -LiteralPath $src -PathType Container) {
        $out = cmd /c mklink /D "$dest" "$src" 2>&1
    } else {
        $out = cmd /c mklink "$dest" "$src" 2>&1
    }
    if ($LASTEXITCODE -ne 0) { throw "mklink failed for ${dest}: $out" }
    Note "linked: $dest"
}

# Every link this script makes: destination => source.
function Get-Links($userHome, $docs, $localAppData) {
    $profileSrc = Join-Path $Dotfiles 'windows\powershell\profile.ps1'
    [ordered]@{
        $ManagedDest = $ManagedSrc
        (Join-Path $docs 'PowerShell\Microsoft.PowerShell_profile.ps1') = $profileSrc
        (Join-Path $docs 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1') = $profileSrc
        (Join-Path $userHome '.config\starship.toml') = (Join-Path $Dotfiles 'configs\starship\.config\starship.toml')
        (Join-Path $localAppData 'nvim') = (Join-Path $Dotfiles 'configs\nvim\.config\nvim')
    }
}

# A link that points at $src and was made elevated (owned by Administrators).
function Test-TrustedLink($dest, $src) {
    if ((Get-LinkTarget $dest) -ne $src) { return $false }
    $owner = (Get-Acl -LiteralPath $dest).GetOwner([System.Security.Principal.SecurityIdentifier]).Value
    return ($owner -eq 'S-1-5-32-544')
}

# Machine-wide packages from winget-packages-machine.json not yet installed.
function Get-MissingMachinePackages {
    $ids = (Get-Content $MachinePackages -Raw | ConvertFrom-Json).Sources[0].Packages.PackageIdentifier
    $installed = winget list --scope machine --source winget --disable-interactivity --accept-source-agreements | Out-String
    @($ids | Where-Object { $installed -notmatch [regex]::Escape($_) })
}

function Test-DevMode {
    $v = Get-ItemProperty -Path $DevModeKey -Name AllowDevelopmentWithoutDevLicense -ErrorAction SilentlyContinue
    return ($v -and $v.AllowDevelopmentWithoutDevLicense -eq 1)
}

# --- Elevated part: run by the UAC prompt below, nothing else -----------------
if ($AdminStep) {
    New-Item -Path $DevModeKey -Force | Out-Null
    Set-ItemProperty -Path $DevModeKey -Name AllowDevelopmentWithoutDevLicense -Value 1 -Type DWord
    $links = Get-Links $UserHome $UserDocs $UserLocalAppData
    foreach ($dest in $links.Keys) {
        $src = $links[$dest]
        if (Test-TrustedLink $dest $src) { continue }
        # A link made unelevated, or pointing elsewhere: made again here.
        $item = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
        if ($item -and $item.LinkType) {
            if ($item.PSIsContainer) { cmd /c rmdir "$dest" | Out-Null } else { Remove-Item -LiteralPath $dest -Force }
        }
        Link-Item $src $dest
    }
    winget import --import-file $MachinePackages `
        --no-upgrade --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Null
    exit 0
}

# --- ~/.dotfilesrc --------------------------------------------------------------
$rc = Join-Path $HOME '.dotfilesrc'
if (-not (Test-Path $rc)) {
    Copy-Item (Join-Path $Dotfiles '.dotfilesrc.template') $rc
    Say "Created $rc from the template; edit it and re-run if its values are not yours"
}
$cfg = @{}
foreach ($line in Get-Content $rc) {
    if ($line -match '^\s*export\s+(DOTFILES_[A-Z0-9_]+)=(.*)$') {
        $cfg[$Matches[1]] = $Matches[2].Trim().Trim('"').Trim("'")
    }
}

# --- Admin step -----------------------------------------------------------------
Say 'Developer Mode, links and machine-wide tools'
$docs = [Environment]::GetFolderPath('MyDocuments')
$links = Get-Links $HOME $docs $env:LOCALAPPDATA
$untrusted = @($links.Keys | Where-Object { -not (Test-TrustedLink $_ $links[$_]) })
if ((Test-DevMode) -and $untrusted.Count -eq 0 -and (Get-MissingMachinePackages).Count -eq 0) {
    Note 'already set'
} else {
    Note 'asking Windows for admin approval (UAC)...'
    $p = Start-Process -FilePath 'powershell.exe' -Verb RunAs -Wait -PassThru -WindowStyle Hidden `
        -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-AdminStep',
            '-UserHome', "`"$HOME`"", '-UserDocs', "`"$docs`"", '-UserLocalAppData', "`"$env:LOCALAPPDATA`"")
    if ($p.ExitCode -ne 0 -or -not (Test-DevMode)) { throw 'The admin step did not finish.' }
    Note 'Developer Mode on'
}
foreach ($dest in $links.Keys) {
    if (Test-TrustedLink $dest $links[$dest]) { Note "linked: $dest" } else { throw "Not linked: $dest" }
}
$missing = Get-MissingMachinePackages
if ($missing.Count) { throw "Not installed machine-wide: $($missing -join ', ')" }
Note 'command-line tools installed for all users'

# --- Packages -------------------------------------------------------------------
Say 'Packages (winget)'
winget import --import-file (Join-Path $PSScriptRoot 'winget-packages.json') `
    --no-upgrade --accept-package-agreements --accept-source-agreements --disable-interactivity
# winget exits non-zero when a package is already installed, so the exit code
# says nothing; the commands below are checked instead.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

Say 'Claude Code and Codex'
if (Get-Command claude -ErrorAction SilentlyContinue) { Note 'claude installed' } else {
    # The native installer, which updates itself, as on macOS and Linux.
    Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
}
if (Get-Command codex -ErrorAction SilentlyContinue) { Note 'codex installed' } else {
    npm install -g @openai/codex
}

# python3 on Windows is the Microsoft Store stub unless a real one comes first.
$py = Get-Command python -ErrorAction SilentlyContinue
$py3 = Get-Command python3 -ErrorAction SilentlyContinue
if ($py -and $py.Source -notlike '*WindowsApps*' -and (-not $py3 -or $py3.Source -like '*WindowsApps*')) {
    Copy-Item $py.Source (Join-Path (Split-Path $py.Source) 'python3.exe')
    Note 'python3.exe added beside python.exe'
}

# --- Git ------------------------------------------------------------------------
Say 'Git'
if ($cfg.DOTFILES_GIT_USER_NAME) { git config --global user.name $cfg.DOTFILES_GIT_USER_NAME }
if ($cfg.DOTFILES_GIT_USER_EMAIL) { git config --global user.email $cfg.DOTFILES_GIT_USER_EMAIL }
git config --global color.ui true
git config --global pull.rebase false
git config --global init.defaultBranch master
git config --global core.longpaths true
git config --global core.pager delta
git config --global interactive.diffFilter 'delta --color-only'
git config --global delta.navigate true
git config --global merge.conflictStyle zdiff3
if ($cfg.DOTFILES_GIT_PERSONAL_EMAIL -and $cfg.DOTFILES_GIT_PERSONAL_DIR) {
    $personal = Join-Path $HOME '.config\git\personal.gitconfig'
    New-Item -ItemType Directory -Force -Path (Split-Path $personal) | Out-Null
    git config --file $personal user.email $cfg.DOTFILES_GIT_PERSONAL_EMAIL
    git config --global "includeIf.gitdir/i:$($cfg.DOTFILES_GIT_PERSONAL_DIR).path" '~/.config/git/personal.gitconfig'
}
Note 'done'

Say 'Finished. Open a new terminal to pick up the profile.'
