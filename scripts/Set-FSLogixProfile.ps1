<#
.SYNOPSIS
    Configures FSLogix Profile Containers on an Entra ID-joined AVD session host.

.DESCRIPTION
    Points FSLogix at an Azure Files share that uses Microsoft Entra Kerberos authentication,
    and enables Kerberos ticket retrieval so Entra-joined hosts can reach the share.

    Safe to run more than once: each value is reported as SET (changed) or UNCHANGED.

    Run it on the session host as an administrator, or let Terraform run it for you
    (terraform/session-hosts.tf, azurerm_virtual_machine_run_command.fslogix).

.EXAMPLE
    .\Set-FSLogixProfile.ps1 -StorageAccountName stavdlab1a2b3c
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $StorageAccountName,

    [string] $ShareName = 'profiles',

    [int] $ProfileSizeMB = 30000
)

$ErrorActionPreference = 'Stop'

$frx = 'C:\Program Files\FSLogix\Apps\frx.exe'
if (-not (Test-Path $frx)) {
    throw "FSLogix is not installed at '$frx'. Use a Windows multi-session AVD image, or install FSLogix first."
}

$vhdLocation = "\\$StorageAccountName.file.core.windows.net\$ShareName"

function Set-RegValue {
    param(
        [string] $Path,
        [string] $Name,
        [object] $Value,
        [ValidateSet('DWord', 'String', 'MultiString')] [string] $Type
    )

    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }

    $current = (Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue).$Name
    $same = if ($Type -eq 'MultiString') {
        ($null -ne $current) -and (@($current) -join '|') -eq (@($Value) -join '|')
    } else {
        "$current" -eq "$Value"
    }

    if ($same) {
        Write-Output ("UNCHANGED  {0}\{1}" -f $Path, $Name)
    } else {
        New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
        Write-Output ("SET        {0}\{1} = {2}" -f $Path, $Name, (@($Value) -join ';'))
    }
}

# --- FSLogix Profile Containers ---
$fsl = 'HKLM:\SOFTWARE\FSLogix\Profiles'
Set-RegValue $fsl 'Enabled'                              1               'DWord'
Set-RegValue $fsl 'VHDLocations'                         @($vhdLocation) 'MultiString'
Set-RegValue $fsl 'VolumeType'                           'VHDX'          'String'
Set-RegValue $fsl 'SizeInMBs'                            $ProfileSizeMB  'DWord'
Set-RegValue $fsl 'IsDynamic'                            1               'DWord'
Set-RegValue $fsl 'DeleteLocalProfileWhenVHDShouldApply' 1               'DWord'
Set-RegValue $fsl 'FlipFlopProfileDirectoryName'         1               'DWord'
Set-RegValue $fsl 'PreventLoginWithFailure'              1               'DWord'
Set-RegValue $fsl 'PreventLoginWithTempProfile'          1               'DWord'

# --- Entra Kerberos for Azure Files (required on Entra ID-joined hosts) ---
Set-RegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\Kerberos\Parameters' 'CloudKerberosTicketRetrievalEnabled' 1 'DWord'
Set-RegValue 'HKLM:\SOFTWARE\Policies\Microsoft\AzureADAccount' 'LoadCredKeyFromProfile' 1 'DWord'

# --- Keep local administrators out of FSLogix so you can always sign in to fix things ---
$excludeGroup = 'FSLogix Profile Exclude List'
$admins = Get-LocalGroupMember -Group 'Administrators' | Where-Object PrincipalSource -eq 'Local'
foreach ($admin in $admins) {
    $already = Get-LocalGroupMember -Group $excludeGroup -ErrorAction SilentlyContinue |
        Where-Object Name -eq $admin.Name
    if ($already) {
        Write-Output ("SKIPPED    {0} already in '{1}'" -f $admin.Name, $excludeGroup)
    } else {
        Add-LocalGroupMember -Group $excludeGroup -Member $admin.Name
        Write-Output ("ADDED      {0} to '{1}'" -f $admin.Name, $excludeGroup)
    }
}

Write-Output "FSLogix points at $vhdLocation. Restart the host for the Kerberos change to take effect."
