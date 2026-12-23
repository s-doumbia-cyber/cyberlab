<#
.SYNOPSIS
  Installs the Wazuh agent on a Windows machine and checks that it really runs.
#>
#Requires -RunAsAdministrator
param(
    [string]$Manager = "10.10.10.30",
    [string]$Version = "4.14.7",
    [string]$AgentName = $env:COMPUTERNAME
)
$ErrorActionPreference = "Stop"

if (-not (Test-NetConnection $Manager -Port 1514 -InformationLevel Quiet)) {
    throw "Cannot reach $Manager on port 1514. Check the network first."
}

$msi = Join-Path $env:TEMP "wazuh-agent-$Version.msi"
Invoke-WebRequest -Uri "https://packages.wazuh.com/4.x/windows/wazuh-agent-$Version-1.msi" -OutFile $msi -UseBasicParsing

$signature = Get-AuthenticodeSignature $msi
if ($signature.Status -ne "Valid") {
    throw "The installer signature is not valid: $($signature.Status)"
}

# Wait for the installer and read its exit code: silent mode hides errors.
$arguments = "/i `"$msi`" /q WAZUH_MANAGER=`"$Manager`" WAZUH_AGENT_NAME=`"$AgentName`""
$process = Start-Process msiexec.exe -ArgumentList $arguments -Wait -PassThru
if ($process.ExitCode -notin 0, 3010) {
    throw "The installer failed with exit code $($process.ExitCode)."
}

Start-Service WazuhSvc
Get-Service WazuhSvc
