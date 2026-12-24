#Requires -Version 5.1

$ErrorActionPreference = 'Stop'
$appName = 'zt-terraform-identity-governance'
$appJson = az ad app list --display-name $appName --only-show-errors -o json
if ($LASTEXITCODE -ne 0) {
    throw 'Unable to look up the Stack 05 app registration with Azure CLI.'
}

$appRegistrations = ($appJson -join "`n") | ConvertFrom-Json
$apps = @($appRegistrations | Where-Object displayName -eq $appName)
if ($apps.Count -ne 1 -or -not $apps[0].appId) {
    throw 'Expected exactly one Stack 05 app registration.'
}

$now = Get-Date
$certificates = @(Get-ChildItem Cert:\CurrentUser\My | Where-Object {
    $_.Subject -eq "CN=$appName" -and $_.HasPrivateKey -and
        $_.NotBefore -le $now -and $_.NotAfter -gt $now
})
if ($certificates.Count -ne 1) {
    throw 'Expected exactly one valid Stack 05 certificate with a private key in CurrentUser\My.'
}

$bundle = Join-Path ([System.IO.Path]::GetTempPath()) "zt-stack05-$([guid]::NewGuid()).pfx"
$passwordBytes = New-Object byte[] 32
$random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $random.GetBytes($passwordBytes)
} finally {
    $random.Dispose()
}
$bundlePassword = [Convert]::ToBase64String($passwordBytes)
$credentialVariables = @{
    TF_VAR_graph_client_id            = $apps[0].appId
    TF_VAR_graph_certificate_password = $bundlePassword
    TF_VAR_graph_client_certificate  = $null
}
$previousValues = @{}
foreach ($name in $credentialVariables.Keys) {
    $previousValues[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}

try {
    $securePassword = ConvertTo-SecureString $bundlePassword -AsPlainText -Force
    Export-PfxCertificate -Cert $certificates[0] -FilePath $bundle -Password $securePassword `
        -CryptoAlgorithmOption TripleDES_SHA1 -ChainOption EndEntityCertOnly -NoProperties -NoClobber | Out-Null
    $credentialVariables.TF_VAR_graph_client_certificate = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($bundle))
    Remove-Item -LiteralPath $bundle
    foreach ($name in $credentialVariables.Keys) {
        [Environment]::SetEnvironmentVariable($name, $credentialVariables[$name], 'Process')
    }

    terraform "-chdir=$PSScriptRoot" plan -input=false -detailed-exitcode -no-color
    $planExitCode = $LASTEXITCODE
    Write-Output "Terraform detailed exit code: $planExitCode"
} finally {
    foreach ($name in $previousValues.Keys) {
        [Environment]::SetEnvironmentVariable($name, $previousValues[$name], 'Process')
    }
    if (Test-Path -LiteralPath $bundle) {
        Remove-Item -LiteralPath $bundle
    }
}

exit $planExitCode
