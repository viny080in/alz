[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$OrganizationUrl,

    [Parameter(Mandatory = $true)]
    [string]$Project,

    [string]$SubscriptionId,

    [string]$ServicePrincipalName = "alz-azure-devops-sp",

    [string]$ServiceConnectionName = "azure-rm-connection",

    [string]$Role = "Contributor",

    [string]$Scope,

    [switch]$EnableForAllPipelines,

    [securestring]$Pat
)

$ErrorActionPreference = "Stop"

function Assert-AzCli {
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw "Azure CLI is not installed or not available on PATH."
    }

    az extension add --name azure-devops --only-show-errors *> $null

    $account = az account show --only-show-errors 2>$null | ConvertFrom-Json
    if (-not $account) {
        throw "You are not signed in to Azure CLI. Run 'az login' and try again."
    }

    return $account
}

$account = Assert-AzCli

if (-not $SubscriptionId) {
    $SubscriptionId = [string]$account.id
}

$subscription = az account show --subscription $SubscriptionId --only-show-errors | ConvertFrom-Json
if (-not $subscription) {
    throw "Could not find subscription '$SubscriptionId'."
}

$TenantId = [string]$subscription.tenantId
$SubscriptionName = [string]$subscription.name
$Scope = if ($Scope) { $Scope } else { "/subscriptions/$SubscriptionId" }

$oldPat = $env:AZURE_DEVOPS_EXT_PAT
$oldAzureRmSecret = $env:AZURE_DEVOPS_EXT_AZURE_RM_SERVICE_PRINCIPAL_KEY

try {
    if ($Pat) {
        $env:AZURE_DEVOPS_EXT_PAT = $Pat | ConvertFrom-SecureString -AsPlainText
    }
    elseif (-not $env:AZURE_DEVOPS_EXT_PAT) {
        $patPrompt = Read-Host "Enter Azure DevOps PAT" -AsSecureString
        $env:AZURE_DEVOPS_EXT_PAT = $patPrompt | ConvertFrom-SecureString -AsPlainText
    }

    Write-Host "Creating or updating service principal '$ServicePrincipalName'..."
    $spJson = az ad sp create-for-rbac `
        --name $ServicePrincipalName `
        --role $Role `
        --scopes $Scope `
        --only-show-errors `
        --output json | ConvertFrom-Json

    if (-not $spJson.appId -or -not $spJson.password) {
        throw "Azure CLI did not return the service principal application ID and secret."
    }

    $env:AZURE_DEVOPS_EXT_AZURE_RM_SERVICE_PRINCIPAL_KEY = [string]$spJson.password

    Write-Host "Creating Azure DevOps service connection '$ServiceConnectionName'..."
    $endpoint = az devops service-endpoint azurerm create `
        --name $ServiceConnectionName `
        --organization $OrganizationUrl `
        --project $Project `
        --azure-rm-service-principal-id $spJson.appId `
        --azure-rm-subscription-id $SubscriptionId `
        --azure-rm-subscription-name $SubscriptionName `
        --azure-rm-tenant-id $TenantId `
        --output json | ConvertFrom-Json

    if (-not $endpoint.id) {
        throw "Azure DevOps did not return the created service connection ID."
    }

    if ($EnableForAllPipelines) {
        az devops service-endpoint update `
            --id $endpoint.id `
            --enable-for-all true `
            --organization $OrganizationUrl `
            --project $Project `
            --only-show-errors | Out-Null
    }

    [PSCustomObject]@{
        ServiceConnectionName = $ServiceConnectionName
        ServiceConnectionId = [string]$endpoint.id
        OrganizationUrl = $OrganizationUrl
        Project = $Project
        SubscriptionId = $SubscriptionId
        TenantId = $TenantId
        ServicePrincipalName = $ServicePrincipalName
        ServicePrincipalId = [string]$spJson.appId
        Scope = $Scope
        Role = $Role
        EnabledForAllPipelines = [bool]$EnableForAllPipelines
    }
}
finally {
    $env:AZURE_DEVOPS_EXT_PAT = $oldPat
    $env:AZURE_DEVOPS_EXT_AZURE_RM_SERVICE_PRINCIPAL_KEY = $oldAzureRmSecret
}
