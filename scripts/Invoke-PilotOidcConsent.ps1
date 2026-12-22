#requires -Version 7.4
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][guid]$TenantId,
    [Parameter(Mandatory)][guid]$ClientId,
    [Parameter(Mandatory)][guid]$PilotObjectId,
    [Parameter(Mandatory)][guid]$PilotGroupObjectId,
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$azCommand = if ($IsWindows) { 'az.cmd' } else { 'az' }
$az = Get-Command $azCommand -CommandType Application | Select-Object -First 1
$cloud = & $az.Source cloud show --query name --output tsv --only-show-errors
if ($LASTEXITCODE -ne 0 -or $cloud -cne 'AzureCloud') {
    throw 'Select the Azure public cloud for this lab.'
}
$account = & $az.Source account show --query '{tenant:tenantId,type:user.type}' --output json --only-show-errors | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or $account.tenant -ne $TenantId -or $account.type -cne 'user') {
    throw 'Use an Azure CLI user session in the intended lab tenant.'
}
$rawToken = & $az.Source account get-access-token --resource-type ms-graph --tenant $TenantId --query accessToken --output tsv --only-show-errors
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($rawToken)) {
    throw 'Azure CLI did not return a Microsoft Graph access token.'
}
$graphToken = ConvertTo-SecureString $rawToken -AsPlainText -Force
$rawToken = $null

$graphApi = 'https://graph.microsoft.com/v1.0'
$defaultRoleId = [guid]::Empty.ToString()
$roleScopes = @('openid', 'profile')
$scopeText = $roleScopes -join ' '

function Read-GraphResource([string]$Path) {
    Invoke-RestMethod -Method Get -Uri "$graphApi/$Path" -Authentication Bearer -Token $graphToken -MaximumRedirection 0
}

function Read-GraphCollection([string]$Path) {
    $response = Read-GraphResource $Path
    if ($null -eq $response.value -or $response.'@odata.nextLink') {
        throw 'Expected a complete, unpaginated lab inventory. Review the existing configuration.'
    }
    $response.value
}

$registration = Read-GraphResource ('applications(appId=''{0}'')?$select=displayName,signInAudience,web' -f $ClientId)
if ($registration.displayName -cne 'app-zt-mfa-pilot-lab' -or $registration.signInAudience -cne 'AzureADMyOrg' -or
    $registration.web.redirectUris.Count -ne 1 -or $registration.web.redirectUris[0] -cne 'https://localhost:5001/signin-oidc') {
    throw 'The application registration differs from the lab specification.'
}

$application = Read-GraphResource ('servicePrincipals(appId=''{0}'')?$select=id,displayName,accountEnabled,appRoleAssignmentRequired,appOwnerOrganizationId' -f $ClientId)
if ($application.displayName -cne 'app-zt-mfa-pilot-lab' -or !$application.accountEnabled -or
    !$application.appRoleAssignmentRequired -or $application.appOwnerOrganizationId -ne $TenantId) {
    throw 'The enterprise application differs from the lab specification.'
}

$assigned = @(Read-GraphCollection ('servicePrincipals/{0}/appRoleAssignedTo?$select=appRoleId,principalId,principalType,resourceId' -f $application.id))
if ($assigned.Count -ne 1 -or $assigned[0].principalType -cne 'Group' -or
    $assigned[0].principalId -ne $PilotGroupObjectId -or $assigned[0].resourceId -ne $application.id -or
    $assigned[0].appRoleId -ne $defaultRoleId) {
    throw 'Expected exactly one Default Access assignment for the selected pilot group.'
}

$group = Read-GraphResource ('groups/{0}?$select=displayName,securityEnabled' -f $PilotGroupObjectId)
$members = @(Read-GraphCollection ('groups/{0}/members?$select=id' -f $PilotGroupObjectId))
$pilot = Read-GraphResource ('users/{0}?$select=accountEnabled,userType' -f $PilotObjectId)
if ($group.displayName -cne 'grp-zt-ca-pilot' -or !$group.securityEnabled -or $members.Count -ne 1 -or
    $members[0].id -ne $PilotObjectId -or !$pilot.accountEnabled -or $pilot.userType -cne 'Member') {
    throw 'Expected the enabled pilot Member as the only direct member of the pilot group.'
}

$resource = Read-GraphResource 'servicePrincipals(appId=''00000003-0000-0000-c000-000000000000'')?$select=id,oauth2PermissionScopes'
$enabledScopes = @($resource.oauth2PermissionScopes | Where-Object { $_.isEnabled -and $_.value -cin $roleScopes } |
    Select-Object -ExpandProperty value | Sort-Object -Unique)
if (($enabledScopes -join ' ') -cne $scopeText) {
    throw 'Microsoft Graph does not expose both expected OIDC scopes as enabled.'
}

function Get-AppGrants {
    Read-GraphCollection ('oauth2PermissionGrants?$filter=clientId%20eq%20%27{0}%27&$select=clientId,resourceId,consentType,principalId,scope' -f $application.id)
}

function Test-ExpectedGrant($Grant) {
    $listedScopes = @($Grant.scope -split '\s+' | Where-Object { $_ } | Sort-Object)
    return ($Grant.clientId -eq $application.id -and $Grant.resourceId -eq $resource.id -and
        $Grant.consentType -ceq 'Principal' -and $Grant.principalId -eq $PilotObjectId -and
        ($listedScopes -join ' ') -ceq $scopeText)
}

$existing = @(Get-AppGrants)
if ($existing.Count -eq 1 -and (Test-ExpectedGrant $existing[0])) {
    'Verified existing pilot-only grant for openid and profile.'
    return
}
if ($existing.Count -ne 0) {
    throw 'Unexpected delegated grants exist for the lab app. Review them before continuing.'
}
if (!$Apply) {
    'Preflight complete. Proposed grant is Principal for the selected pilot, with openid and profile.'
    return
}

if ($PSCmdlet.ShouldProcess('app-zt-mfa-pilot-lab and the selected pilot', 'Create pilot-only consent for openid and profile')) {
    $requestBody = @{
        clientId = $application.id
        resourceId = $resource.id
        consentType = 'Principal'
        principalId = $PilotObjectId.ToString()
        scope = $scopeText
    } | ConvertTo-Json -Compress
    $created = Invoke-RestMethod -Method Post -Uri "$graphApi/oauth2PermissionGrants" -Body $requestBody -ContentType 'application/json' -Authentication Bearer -Token $graphToken -MaximumRedirection 0
    if (!$created.id -or !(Test-ExpectedGrant $created)) {
        throw 'Grant POST returned unexpected data. Inspect the app grants before retrying.'
    }
    # Read by ID to avoid delayed replication of the filtered collection.
    $verified = Read-GraphResource ('oauth2PermissionGrants/{0}' -f $created.id)
    if (!(Test-ExpectedGrant $verified)) {
        throw 'Grant readback differs from the request. Inspect before retrying.'
    }
    'Created and verified pilot-only consent for openid and profile.'
}
