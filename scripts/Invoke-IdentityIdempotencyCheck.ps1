#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidatePattern('^T-[0-9]{2}-[a-z0-9-]+$')]
    [string]$EvidenceFolder = 'T-04-group-based-licensing',
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*\.txt$')]
    [string]$ReportName = '08-group-licensing-idempotency.txt'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Allowlist numeric/status fields. Never return Terraform messages or diagnostics.
function Get-PlanEvidenceSummary {
    param([string]$StandardOutput, [string]$StandardError, [int]$TerraformExitCode)
    $uiSupported = $false
    $version = 'unknown'
    $summary = $null
    $parseErrors = 0
    $errors = 0
    $warnings = 0
    $refreshes = 0
    foreach ($line in ($StandardOutput -split '\r?\n')) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        try {
            $event = $line | ConvertFrom-Json -ErrorAction Stop
            switch ($event.type) {
                'version' {
                    $uiSupported = [string]$event.ui -match '^1\.'
                    if ([string]$event.terraform -match '^\d+\.\d+\.\d+([+-][A-Za-z0-9.-]+)?$') {
                        $version = [string]$event.terraform
                    }
                }
                'refresh_complete' { $refreshes++ }
                'diagnostic' {
                    if ($event.diagnostic.severity -eq 'error') { $errors++ }
                    if ($event.diagnostic.severity -eq 'warning') { $warnings++ }
                }
                'change_summary' {
                    if ($event.changes.operation -eq 'plan') {
                        $imports = 0
                        if ($event.changes.PSObject.Properties['import']) { $imports = [int]$event.changes.import }
                        $summary = @{
                            Add = [int]$event.changes.add
                            Change = [int]$event.changes.change
                            Remove = [int]$event.changes.remove
                            Import = $imports
                        }
                    }
                }
            }
        }
        catch { $parseErrors++ }
    }
    $status = 'ERROR'
    if ($TerraformExitCode -eq 2) { $status = 'FAIL' }
    if ($TerraformExitCode -eq 0 -and $uiSupported -and $null -ne $summary -and
        $parseErrors -eq 0 -and $errors -eq 0 -and [string]::IsNullOrWhiteSpace($StandardError)) {
        if ($summary.Add -eq 0 -and $summary.Change -eq 0 -and $summary.Remove -eq 0 -and $summary.Import -eq 0) {
            $status = 'PASS'
        }
    }
    $add = -1; $change = -1; $remove = -1; $import = -1
    if ($null -ne $summary) {
        $add = $summary.Add; $change = $summary.Change; $remove = $summary.Remove; $import = $summary.Import
    }
    [pscustomobject]@{
        Status = $status; TerraformExitCode = $TerraformExitCode; TerraformVersion = $version
        Add = $add; Change = $change; Remove = $remove; Import = $import
        DiagnosticErrors = $errors; DiagnosticWarnings = $warnings
        ParseErrors = $parseErrors; RefreshCompletions = $refreshes
    }
}

$repoPath = Split-Path -Parent $PSScriptRoot
$stackPath = Join-Path $repoPath 'terraform/stacks/01-identity-foundation'
$evidencePath = Join-Path (Join-Path $repoPath 'evidence') $EvidenceFolder
$reportPath = Join-Path $evidencePath $ReportName
if (Test-Path -LiteralPath $reportPath) {
    $stem = [System.IO.Path]::GetFileNameWithoutExtension($ReportName)
    $ReportName = $stem + '-' + [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ') + '.txt'
    $reportPath = Join-Path $evidencePath $ReportName
}

$pilotPassword = $null
$startInfo = $null
$process = $null
$stdout = $null
$stderr = $null
$stdoutTask = $null
$stderrTask = $null
try {
    if (-not (Test-Path -LiteralPath (Join-Path $stackPath 'users.tf'))) { throw 'Missing stack configuration.' }
    $terraform = Get-Command terraform -CommandType Application -ErrorAction Stop | Select-Object -First 1
    $pilotPassword = Read-Host 'Initial password for pilot user (same value as apply)' -AsSecureString
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $terraform.Source
    $startInfo.Arguments = 'plan -json -input=false -detailed-exitcode -no-color'
    $startInfo.WorkingDirectory = $stackPath
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    # Change only the child's environment. Ignore hidden CLI flags and debug logs.
    foreach ($name in @('TF_CLI_ARGS', 'TF_CLI_ARGS_plan', 'TF_LOG_PATH')) { $startInfo.EnvironmentVariables.Remove($name) }
    foreach ($name in @('TF_LOG', 'TF_LOG_CORE', 'TF_LOG_PROVIDER')) { $startInfo.EnvironmentVariables[$name] = 'OFF' }
    $startInfo.EnvironmentVariables['TF_VAR_pilot_initial_password'] = [System.Net.NetworkCredential]::new('', $pilotPassword).Password
    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $startInfo
    Write-Host 'Running refreshed Terraform plan; raw output stays private in process memory...'
    $null = $process.Start()
    $stdoutTask = $process.StandardOutput.ReadToEndAsync()
    $stderrTask = $process.StandardError.ReadToEndAsync()
    $process.WaitForExit()
    $nativeExitCode = $process.ExitCode
    $stdout = $stdoutTask.GetAwaiter().GetResult()
    $stderr = $stderrTask.GetAwaiter().GetResult()
    $result = Get-PlanEvidenceSummary -StandardOutput $stdout -StandardError $stderr -TerraformExitCode $nativeExitCode
}
catch {
    # Exceptions can include private paths or diagnostics; publish no exception text.
    $result = Get-PlanEvidenceSummary -StandardOutput '' -StandardError '' -TerraformExitCode 1
}
finally {
    if ($null -ne $startInfo) { $startInfo.EnvironmentVariables.Remove('TF_VAR_pilot_initial_password') }
    if ($null -ne $pilotPassword) { $pilotPassword.Dispose() }
    if ($null -ne $process) { $process.Dispose() }
    $stdout = $null; $stderr = $null; $stdoutTask = $null; $stderrTask = $null
}

$report = @(
    'Terraform identity foundation idempotency - sanitised evidence'
    ('Recorded (UTC): ' + [DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss'))
    'Stack: terraform/stacks/01-identity-foundation'
    'Configuration: working tree at execution time'
    'Command: terraform plan -json -input=false -detailed-exitcode -no-color'
    ('Terraform version: ' + $result.TerraformVersion)
    ('Terraform detailed exit code: ' + $result.TerraformExitCode)
    ('Planned resources: add=' + $result.Add + ', change=' + $result.Change + ', remove=' + $result.Remove + ', import=' + $result.Import)
    ('Completed refresh events: ' + $result.RefreshCompletions)
    ('Diagnostic errors: ' + $result.DiagnosticErrors + '; warnings: ' + $result.DiagnosticWarnings)
    ('Unparsed events: ' + $result.ParseErrors)
    ('Result: ' + $result.Status)
    'PASS requires exit 0, supported JSON UI, a zero-change plan summary and no errors or unparsed output.'
    'Counts of -1 mean no valid change summary was available.'
    'FAIL means changes detected; ERROR means the result could not be verified. Do not apply based on this helper.'
    'Only allowlisted status/count fields are published; no raw messages, resource values, IDs, UPNs or passwords.'
    'Raw stdout/stderr were captured in memory only. No binary plan or raw-output file was requested.'
    'Default refresh is enabled. Inherited TF_CLI_ARGS flags and Terraform debug logging are disabled for the child.'
    'Normal remote-state read/locking and local Terraform backend/cache activity can still occur.'
    'The initial password remains in Terraform state under the existing lab design; this helper does not change that.'
)
$null = New-Item -ItemType Directory -Path $evidencePath -Force
[System.IO.File]::WriteAllText($reportPath, ($report -join "`n") + "`n", [System.Text.UTF8Encoding]::new($false))
Write-Output ($report -join "`n")
Write-Output ('Saved: evidence/' + $EvidenceFolder + '/' + $ReportName)
if ($result.Status -eq 'PASS') { exit 0 }
if ($result.Status -eq 'FAIL') { exit 2 }
exit 1
