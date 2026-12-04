<#
.SYNOPSIS
    One-time tenant setting for Azure Virtual Desktop single sign-on.

.DESCRIPTION
    The host pool property enablerdsaadauth:i:1 is not enough on its own.
    Microsoft Entra authentication for RDP must also be enabled on two
    service principals in your tenant:
      - Microsoft Remote Desktop  (a4a365df-50f1-4397-bc59-1a1564b8bb9c)
      - Windows Cloud Login       (270efc09-cd0d-444b-a71f-39af4910ec45)

    Needs the Microsoft Graph PowerShell SDK and an account with the
    Application Administrator or Cloud Application Administrator role.

    Optional, not done here: hide the first-connection consent prompt by
    configuring target device groups. See
    https://learn.microsoft.com/azure/virtual-desktop/configure-single-sign-on
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Applications
Connect-MgGraph -Scopes 'Application.Read.All', 'Application-RemoteDesktopConfig.ReadWrite.All' -NoWelcome

$apps = @(
    @{ Name = 'Microsoft Remote Desktop'; AppId = 'a4a365df-50f1-4397-bc59-1a1564b8bb9c' },
    @{ Name = 'Windows Cloud Login';      AppId = '270efc09-cd0d-444b-a71f-39af4910ec45' }
)

foreach ($app in $apps) {
    $sp = Get-MgServicePrincipal -Filter "AppId eq '$($app.AppId)'"
    if (-not $sp) {
        Write-Warning "$($app.Name) service principal not found in this tenant."
        continue
    }

    $enabled = $false
    try {
        $enabled = (Get-MgServicePrincipalRemoteDesktopSecurityConfiguration -ServicePrincipalId $sp.Id).IsRemoteDesktopProtocolEnabled
    } catch {
        # No configuration object yet - treated as not enabled.
    }

    if ($enabled -eq $true) {
        Write-Host "$($app.Name): already enabled"
    } else {
        Update-MgServicePrincipalRemoteDesktopSecurityConfiguration -ServicePrincipalId $sp.Id -IsRemoteDesktopProtocolEnabled
        Write-Host "$($app.Name): enabled"
    }
}

Write-Host ''
Write-Host 'Confirming:'
foreach ($app in $apps) {
    $sp = Get-MgServicePrincipal -Filter "AppId eq '$($app.AppId)'"
    if ($sp) {
        $state = (Get-MgServicePrincipalRemoteDesktopSecurityConfiguration -ServicePrincipalId $sp.Id).IsRemoteDesktopProtocolEnabled
        Write-Host ("  {0,-26} IsRemoteDesktopProtocolEnabled = {1}" -f $app.Name, $state)
    }
}
