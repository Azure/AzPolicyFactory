Describe 'Policy integration workflow PowerShell' {
  BeforeAll {
    $workflowPath = if ($env:POLICY_INTEGRATION_WORKFLOW_PATH) {
      $env:POLICY_INTEGRATION_WORKFLOW_PATH
    } else {
      Join-Path $PSScriptRoot '../../.github/workflows/policy-integration-tests.yml'
    }

    function Get-WorkflowRunBlock {
      param([string]$StepName)
      $workflow = Get-Content -LiteralPath $workflowPath -Raw
      $escapedName = [regex]::Escape($StepName)
      $match = [regex]::Match($workflow, "(?ms)^      - name: $escapedName\r?\n(?:(?!^      - name:).)*?^        run: \|\r?\n(?<body>(?: {10}[^\r\n]*\r?\n)+)")
      if (-not $match.Success) {
        throw "Run block not found: $StepName"
      }
      [scriptblock]::Create($match.Groups['body'].Value)
    }
  }

  It 'does not insert workflow expressions into PowerShell source' {
    $workflow = Get-Content -LiteralPath $workflowPath -Raw
    $runBlocks = [regex]::Matches($workflow, '(?m)^        run: \|\r?\n(?:(?: {10}.*)?\r?\n)*')
    $runBlocks.Count | Should -BeGreaterThan 0
    foreach ($runBlock in $runBlocks) {
      $runBlock.Value | Should -Not -Match '\$\{\{'
    }
  }

  It 'passes scan subscription names as literal data' {
    $runBlock = Get-WorkflowRunBlock 'Initiate Policy Compliance Scan'
    $payload = "['name''; throw ''injected'']"
    $oldScript = $env:complianceScanScriptPath
    $oldConfig = $env:testGlobalConfigFilePath
    $oldNames = $env:COMPLIANCE_SCAN_SUB_NAMES
    try {
      Set-Content -LiteralPath (Join-Path $TestDrive 'scan.ps1') -Value 'param($testGlobalConfigFilePath, $complianceScanSubNames) $complianceScanSubNames'
      $env:complianceScanScriptPath = 'scan.ps1'
      $env:testGlobalConfigFilePath = 'config.jsonc'
      $env:COMPLIANCE_SCAN_SUB_NAMES = $payload
      Push-Location $TestDrive
      (& $runBlock) | Should -Be $payload
    } finally {
      Pop-Location
      $env:complianceScanScriptPath = $oldScript
      $env:testGlobalConfigFilePath = $oldConfig
      $env:COMPLIANCE_SCAN_SUB_NAMES = $oldNames
    }
  }

  It 'rejects a command in a numeric delay without executing it' {
    $runBlock = Get-WorkflowRunBlock 'Get Test Config'
    $oldValues = @{}
    $values = @{
      getTestConfigsScript = 'config.ps1'
      testDirectory = '.'
      testIgnoreFileName = '.testignore'
      INCLUDED_DIRECTORY = 'example'
      POLICY_DELAY = "1; throw 'injected'"
      APPEND_MODIFY_DELAY = '2'
      DINE_DELAY = '3'
      LOCAL_CONFIG_NAME = 'config.json'
      TEST_SCRIPT_NAME = 'tests.ps1'
      SKIP_TEST = 'false'
    }
    try {
      Set-Content -LiteralPath (Join-Path $TestDrive 'config.ps1') -Value 'param($directory, $ignoreFileName, $includedDirectory, [int]$policyComplianceStateDelay, [int]$appendModifyDelay, [int]$DINEDelay, $testLocalConfigFileName, $testScriptName, $skip) "$includedDirectory|$policyComplianceStateDelay|$appendModifyDelay|$DINEDelay"'
      foreach ($key in $values.Keys) {
        $oldValues[$key] = [Environment]::GetEnvironmentVariable($key)
        [Environment]::SetEnvironmentVariable($key, $values[$key])
      }
      Push-Location $TestDrive
      $env:POLICY_DELAY = '1'
      (& $runBlock) | Should -Be 'example|1|2|3'
      $env:POLICY_DELAY = $values.POLICY_DELAY
      $failure = $null
      try { & $runBlock } catch { $failure = $_ }
      ($null -ne $failure) | Should -BeTrue
      $failure.FullyQualifiedErrorId | Should -Match 'ParameterArgumentTransformationError'
    } finally {
      Pop-Location
      foreach ($key in $values.Keys) {
        [Environment]::SetEnvironmentVariable($key, $oldValues[$key])
      }
    }
  }
}
