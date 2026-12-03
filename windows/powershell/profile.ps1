# PowerShell profile, shared by PowerShell 7 and Windows PowerShell 5.1.
# windows/install.ps1 links both profile paths to this file. The aliases and the
# hugo function match configs/bash/.config/bash/aliases.

$env:DOTFILES_DIR = Join-Path $HOME '.local\share\dotfiles'
$env:LESS = '-rF'

# PowerShell aliases cannot take arguments, so the ones with arguments are functions.
Set-Alias -Name gg -Value lazygit
Set-Alias -Name lg -Value lazygit
Set-Alias -Name ff -Value Clear-Host
function be { bundle exec @args }

function src  { Set-Location (Join-Path $HOME 'src') }
function sand { Set-Location (Join-Path $HOME 'src\sandbox') }
function cun  { Set-Location (Join-Path $HOME 'src\myunio\unio') }
function cnj  { Set-Location (Join-Path $HOME 'src\nj\nj') }
function cop  { Set-Location (Join-Path $HOME 'src\outport') }
function dot  { Set-Location $env:DOTFILES_DIR }

# Hugo - executive coach assistant
function hugo {
    $dir = Join-Path $HOME 'src\hugo'
    if (-not (Test-Path $dir -PathType Container)) {
        Write-Error '~/src/hugo directory not found'
        return
    }
    switch -Regex ($args[0]) {
        '^(-h|--help)$' {
            'hugo              - cd to ~/src/hugo and open claude'
            'hugo [prompt]     - cd to ~/src/hugo and open claude with prompt'
            'hugo cd|-d        - cd to ~/src/hugo only'
            'hugo -r|--resume  - cd to ~/src/hugo and resume last session'
            return
        }
        '^(cd|-d)$'       { Set-Location $dir; return }
        '^(-r|--resume)$' { Set-Location $dir; claude --resume; return }
    }
    Set-Location $dir
    claude @args
}

if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (& starship init powershell --print-full-init | Out-String)
}
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& zoxide init powershell | Out-String)
}
