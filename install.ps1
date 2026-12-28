#Requires -RunAsAdministrator

Set-StrictMode -Version Latest

Set-ExecutionPolicy RemoteSigned

# Install Chocolatey
if (-Not (Get-Command choco -errorAction SilentlyContinue)) {
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
}

choco install -y git pwsh gsudo neovide zulip microsoft-windows-terminal element-desktop greenshot firacode mise poshgit xmouse-controls wezterm firefox gh signal

# TODO: accept prompts, but don't update unless necessary
Set-PSRepository -Name 'PSGallery' -InstallationPolicy Trusted
Install-Module PSReadLine
Install-Module PsFzf
Install-Module posh-git

# Don't beep at me
set-service beep -startuptype disabled

# Install WSL
$wsl_info = wsl -l -v
if ($?) {
    echo "WSL is already installed."
}
else {
    wsl --install
}

# Dotfiles and tools
New-Item -ItemType Directory -Force "$HOME\.vim" > $null
$env:MISE_GLOBAL_CONFIG_FILE = "$PSScriptRoot\dotfiles\config\mise\config.toml"
mise dot apply --yes
Remove-Item Env:MISE_GLOBAL_CONFIG_FILE
mise install --yes
