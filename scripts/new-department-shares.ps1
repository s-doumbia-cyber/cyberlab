<#
.SYNOPSIS
  Creates the department folders, SMB shares and NTFS permissions on FILE01.
.NOTES
  Run on the file server, as administrator, in a lab.
  The Active Directory groups must already exist.
#>
#Requires -RunAsAdministrator
param(
    [string]$Root = "C:\Shares",
    [string]$Domain = "CYBERLAB"
)
$ErrorActionPreference = "Stop"

$departments = [ordered]@{
    HR       = "HR_Users"
    IT       = "IT_Admins"
    Finance  = "Finance_Users"
    Security = "Security_Users"
}

function New-Rule([string]$Identity, [string]$Rights, [string]$Propagation = "None") {
    New-Object System.Security.AccessControl.FileSystemAccessRule(
        $Identity, $Rights, "ContainerInherit,ObjectInherit", $Propagation, "Allow")
}

function New-LabShare([string]$Name, [string]$Path) {
    if (-not (Get-SmbShare -Name $Name -ErrorAction SilentlyContinue)) {
        New-SmbShare -Name $Name -Path $Path -FullAccess "Authenticated Users" | Out-Null
    }
}

foreach ($name in $departments.Keys) {
    $path = Join-Path $Root $name
    New-Item -Path $path -ItemType Directory -Force | Out-Null

    # Stop inheriting from the parent, then allow only this department.
    $acl = Get-Acl $path
    $acl.SetAccessRuleProtection($true, $false)
    @($acl.Access) | ForEach-Object { [void]$acl.RemoveAccessRule($_) }
    $acl.AddAccessRule((New-Rule "NT AUTHORITY\SYSTEM" "FullControl"))
    $acl.AddAccessRule((New-Rule "BUILTIN\Administrators" "FullControl"))
    $acl.AddAccessRule((New-Rule "CREATOR OWNER" "FullControl" "InheritOnly"))
    $acl.AddAccessRule((New-Rule "$Domain\$($departments[$name])" "Modify"))
    Set-Acl -Path $path -AclObject $acl

    New-LabShare $name $path
}

# Public keeps inheritance and stays open to any signed-in user.
$public = Join-Path $Root "Public"
New-Item -Path $public -ItemType Directory -Force | Out-Null
$acl = Get-Acl $public
$acl.AddAccessRule((New-Rule "NT AUTHORITY\Authenticated Users" "Modify"))
Set-Acl -Path $public -AclObject $acl
New-LabShare "Public" $public

Get-SmbShare | Where-Object Path -like "$Root\*" | Format-Table Name, Path
