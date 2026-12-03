# Builds a WSL2 Ubuntu distro for agents and builds, running the Linux dotfiles,
# reachable over SSH and kept running from sign-in. Safe to re-run.
#
# Usage, from the dotfiles checkout, after windows\install.ps1:
#   powershell -ExecutionPolicy Bypass -File windows\wsl-agents.ps1 [-Name agents] [-Port 2222]
#
# Asks for one Windows admin approval (UAC) for the Hyper-V firewall rule that
# lets other machines reach the distro's SSH port. Afterwards: sign Claude Code
# in inside the distro (`claude auth login`) and add the machine to Herdr from
# another machine (`hc machine add`).

param(
    [string]$Name = 'agents',
    [int]$Port = 2222,
    [string]$User = $env:USERNAME.ToLower(),
    [int]$MemoryGB = 16,
    [switch]$AdminStep
)

$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = '1'
$Dotfiles = Split-Path -Parent $PSScriptRoot
$RuleName = "WSL-$Name-ssh"
$TaskName = "WSL $Name"
# The VM creator id Windows gives WSL, for Hyper-V firewall rules.
$WslCreatorId = '{40E0AC32-46A5-438A-A0B2-2B479E8F2E90}'

function Say($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Note($msg) { Write-Host "    $msg" }
function To-WslPath($p) { '/mnt/' + $p.Substring(0, 1).ToLower() + ($p.Substring(2) -replace '\\', '/') }
function Invoke-Wsl {
    wsl.exe @args
    if ($LASTEXITCODE -ne 0) { throw "wsl $($args -join ' ') failed ($LASTEXITCODE)" }
}

if ($AdminStep) {
    if (-not (Get-NetFirewallHyperVRule -Name $RuleName -ErrorAction SilentlyContinue)) {
        New-NetFirewallHyperVRule -Name $RuleName -DisplayName "WSL $Name SSH" -Direction Inbound `
            -VMCreatorId $WslCreatorId -Protocol TCP -LocalPorts $Port -Action Allow | Out-Null
    }
    exit 0
}

# --- .wslconfig (shared by every distro on this PC) -------------------------------
Say '.wslconfig'
$wslconfig = Join-Path $HOME '.wslconfig'
if (Test-Path $wslconfig) {
    Note "exists, left as is: $wslconfig"
} else {
    @"
[wsl2]
memory=${MemoryGB}GB
networkingMode=mirrored
vmIdleTimeout=-1

[experimental]
autoMemoryReclaim=gradual
hostAddressLoopback=true
"@ | Set-Content -Path $wslconfig -Encoding ASCII
    Note "written: $wslconfig"
    wsl.exe --shutdown
}

# --- Distro -----------------------------------------------------------------------
Say "Distro $Name"
$existing = (wsl.exe -l -q) -split "`r?`n" | ForEach-Object { $_.Trim() }
if ($existing -contains $Name) {
    Note 'exists'
} else {
    $location = Join-Path $env:LOCALAPPDATA "WSL\$Name"
    Invoke-Wsl --install Ubuntu-24.04 --name $Name --location $location --no-launch
    Note "installed at $location"
}

Say 'System setup (root)'
$setup = To-WslPath (Join-Path $PSScriptRoot 'wsl-agents-setup.sh')
Invoke-Wsl -d $Name -u root -- bash $setup base $User
Invoke-Wsl --terminate $Name   # the next start boots with systemd
Invoke-Wsl -d $Name -u root -- bash $setup services $User $Port

# --- User setup ---------------------------------------------------------------------
Say "User setup ($User)"
$rcSrc = To-WslPath (Join-Path $HOME '.dotfilesrc')
$sshSrc = To-WslPath (Join-Path $HOME '.ssh')
$userScript = @"
set -euo pipefail
mkdir -p ~/.ssh && chmod 700 ~/.ssh
if [ ! -f ~/.dotfilesrc ]; then
  if [ -f '$rcSrc' ]; then cp '$rcSrc' ~/.dotfilesrc; else curl -fsSL https://raw.githubusercontent.com/steveclarke/dotfiles/master/.dotfilesrc.template -o ~/.dotfilesrc; fi
  sed -i -e 's/\r$//' -e 's/^export DOTFILES_INSTALL_GUI=.*/export DOTFILES_INSTALL_GUI=false/' ~/.dotfilesrc
fi
. ~/.dotfilesrc
key="`${DOTFILES_SSH_KEYS_PRIMARY:-}"
if [ -n "`$key" ] && [ ! -f ~/.ssh/`$key ] && [ -f '$sshSrc/'`$key ]; then
  cp '$sshSrc/'`$key '$sshSrc/'`$key.pub ~/.ssh/ && chmod 600 ~/.ssh/`$key
  echo "    copied SSH key `$key from Windows"
fi
[ -d ~/.local/share/dotfiles ] || git clone -q https://github.com/steveclarke/dotfiles.git ~/.local/share/dotfiles
# install.sh asks once to confirm a fresh-system install; this is one.
cd ~/.local/share/dotfiles && echo y | bash install.sh
"@ -replace "`r", ''
$tmp = Join-Path $env:TEMP "wsl-agents-$Name.sh"
[IO.File]::WriteAllText($tmp, $userScript)
Invoke-Wsl -d $Name -u $User -- bash (To-WslPath $tmp)
Remove-Item $tmp

# --- Reachable from other machines, running from sign-in ------------------------------
Say "Firewall rule $RuleName"
if (Get-NetFirewallHyperVRule -Name $RuleName -ErrorAction SilentlyContinue) {
    Note 'exists'
} else {
    Note 'asking Windows for admin approval (UAC)...'
    Start-Process -FilePath 'powershell.exe' -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList @(
        '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"",
        '-Name', $Name, '-Port', $Port, '-AdminStep')
    if (-not (Get-NetFirewallHyperVRule -Name $RuleName -ErrorAction SilentlyContinue)) { throw "Firewall rule $RuleName was not created" }
    Note "allows TCP $Port in"
}

Say "Scheduled task '$TaskName'"
# A headless wsl.exe that never exits keeps the distro up; systemd and linger keep
# sshd and the user's services running inside it. conhost --headless means no
# console window, which would stop the distro if closed. The account is stored by
# name, so renaming the PC means running this script again.
$me = "$env:USERDOMAIN\$env:USERNAME"
$action = New-ScheduledTaskAction -Execute "$env:WINDIR\System32\conhost.exe" `
    -Argument "--headless $env:WINDIR\System32\wsl.exe -d $Name --exec /bin/sleep infinity"
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $me
$trigger.Delay = 'PT1M'
$settings = New-ScheduledTaskSettingsSet -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) `
    -ExecutionTimeLimit ([TimeSpan]::Zero) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
$principal = New-ScheduledTaskPrincipal -UserId $me -LogonType Interactive
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
    -Principal $principal -Force | Out-Null
Start-ScheduledTask -TaskName $TaskName
Note 'registered and started'

Say 'Finished'
Note "SSH:   ssh -p $Port $User@$($env:COMPUTERNAME.ToLower()).home"
Note "Next:  wsl -d $Name, then claude auth login; add it to Herdr from another machine (hc machine add)"
