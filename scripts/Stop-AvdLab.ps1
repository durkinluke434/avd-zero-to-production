<#
.SYNOPSIS
    Stops (deallocates) every running VM in the lab resource group to stop compute charges.

.DESCRIPTION
    Disks and storage still bill a little; run 'terraform destroy' or delete the resource group
    when you've finished a section for good. Use -RemoveBastion to also delete Bastion, which bills hourly.

    Requires the Az PowerShell module and Connect-AzAccount.

.EXAMPLE
    .\Stop-AvdLab.ps1 -ResourceGroupName rg-avdlab-uks

.EXAMPLE
    .\Stop-AvdLab.ps1 -ResourceGroupName rg-avdlab-uks -RemoveBastion
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string] $ResourceGroupName,

    [switch] $RemoveBastion
)

$ErrorActionPreference = 'Stop'

$context = Get-AzContext
if (-not $context) {
    throw 'Not signed in. Run Connect-AzAccount first.'
}
Write-Output "Subscription: $($context.Subscription.Name)"

$vms = Get-AzVM -ResourceGroupName $ResourceGroupName -Status
if (-not $vms) {
    Write-Output "No VMs found in $ResourceGroupName."
}

foreach ($vm in $vms) {
    if ($vm.PowerState -eq 'VM deallocated') {
        Write-Output ("SKIPPED      {0} (already deallocated)" -f $vm.Name)
        continue
    }
    if ($PSCmdlet.ShouldProcess($vm.Name, 'Deallocate')) {
        Stop-AzVM -ResourceGroupName $ResourceGroupName -Name $vm.Name -Force -NoWait | Out-Null
        Write-Output ("DEALLOCATING {0} (was: {1})" -f $vm.Name, $vm.PowerState)
    }
}

if ($RemoveBastion) {
    $bastions = Get-AzBastion -ResourceGroupName $ResourceGroupName
    if (-not $bastions) {
        Write-Output 'SKIPPED      Bastion (none found)'
    }
    foreach ($bastion in $bastions) {
        if ($PSCmdlet.ShouldProcess($bastion.Name, 'Remove Bastion')) {
            Remove-AzBastion -ResourceGroupName $ResourceGroupName -Name $bastion.Name -Force
            Write-Output ("REMOVED      {0}" -f $bastion.Name)
        }
    }
    Write-Output 'If Bastion was deployed by Terraform, also set deploy_bastion = false so the next apply does not recreate it.'
}
