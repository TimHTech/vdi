# EDPD-12246 - Create a new VDI lab from the standard scaffold

[CmdletBinding()]
param (
  [Parameter(Mandatory)]
  [ValidateSet("tnd", "prd", IgnoreCase = $true)]
  [string]$Environment,
  [Parameter(Mandatory)]
  [ValidateSet("uks", "itn", IgnoreCase = $true)]
  [string]$Region,
  [Parameter(Mandatory)]
  [ValidateSet("vdidemo", "vdipers", IgnoreCase = $true)]
  [string]$DesktopType,
  [switch]$WhatIf
)

$ErrorActionPreference = "Stop"

# Select standard naming values using case-insensitive comparison
$Environment = (@("tnd", "prd") -ieq $Environment)[0]
$Region = (@("uks", "itn") -ieq $Region)[0]
$DesktopType = (@("vdidemo", "vdipers") -ieq $DesktopType)[0]

# 1. Repository paths
$RepoRoot = Split-Path -Parent $PSScriptRoot
$ScaffoldPath = Join-Path $RepoRoot "scaffold/lab"
$ConfigPath = Join-Path $RepoRoot "config"

# 2. Validate configuration files
$EnvironmentFile = "${Environment}_environment_conf.yaml"
$RegionFile = "${Environment}_${Region}_region_conf.yaml"

foreach ($File in @($EnvironmentFile, $RegionFile)) {
  if (-not (Test-Path (Join-Path $ConfigPath $File) -PathType Leaf)) {
    throw "Configuration file not found: $File"
  }
}

# 3. Validate scaffold files
$RequiredFiles = @(
  "main.tf",
  "locals.tf",
  "terraform.tf",
  "variables.tf",
  "lab_conf.yaml",
  "README.md"
)

foreach ($File in $RequiredFiles) {
  if (-not (Test-Path (Join-Path $ScaffoldPath $File) -PathType Leaf)) {
    throw "Missing scaffold file: $File"
  }
}

# 4. Discover existing labs
$LabRoot = Join-Path $RepoRoot "environments/$Environment/$Region/lab"
$MaxId = 0

if (Test-Path $LabRoot -PathType Container) {
  foreach ($Folder in (Get-ChildItem -LiteralPath $LabRoot -Directory)) {
    if ($Folder.Name -imatch "^$DesktopType-([0-9]+)$") {
      $Id = [int]$Matches[1]
      if ($Id -gt $MaxId) {
        $MaxId = $Id
      }
    }
  }
}

# 5. Generate lab and workspace names
$LabId = "{0:D2}" -f ($MaxId + 1)
$LabName = "$DesktopType-$LabId"
$LabPath = Join-Path $LabRoot $LabName
$WorkspaceName = "lcp-azure-$Environment-$Region-$DesktopType-$LabId"
$WorkingDirectory = "environments/$Environment/$Region/lab/$LabName"

if (Test-Path -LiteralPath $LabPath) {
  throw "Lab already exists: $LabPath"
}

# 6. Prepare Terraform workspace configuration
$TerraformContent = Get-Content `
  -LiteralPath (Join-Path $ScaffoldPath "terraform.tf") `
  -Raw -Encoding UTF8

$WorkspaceTemplate = "lcp-azure-{env}-{region}-{desktop_type}-{lab_id}"

if (-not $TerraformContent.Contains($WorkspaceTemplate)) {
  throw "Expected workspace placeholder not found."
}

$TerraformContent = $TerraformContent.Replace(
  $WorkspaceTemplate,
  $WorkspaceName
)

# 7. Prepare environment and region configuration
$LocalsContent = Get-Content `
  -LiteralPath (Join-Path $ScaffoldPath "locals.tf") `
  -Raw -Encoding UTF8

if (-not $LocalsContent.Contains("tnd_environment_conf.yaml") -or
    -not $LocalsContent.Contains("tnd_itn_region_conf.yaml")) {
  throw "Scaffold configuration references have changed."
}

$LocalsContent = $LocalsContent.Replace(
  "tnd_environment_conf.yaml",
  $EnvironmentFile
)

$LocalsContent = $LocalsContent.Replace(
  "tnd_itn_region_conf.yaml",
  $RegionFile
)

# 8. Prepare README content
$EnvironmentLabel = $Environment.ToUpperInvariant()

$RegionLabel = switch ($Region) {
  "uks" { "UK South" }
  "itn" { "Italy North" }
}

$WorkloadLabel = switch ($DesktopType) {
  "vdipers" { "AVD Personal" }
  "vdidemo" { "VDI Demo" }
}

$ReadmeContent = Get-Content `
  -LiteralPath (Join-Path $ScaffoldPath "README.md") `
  -Raw -Encoding UTF8

$ReadmeContent = $ReadmeContent -replace `
  '(?m)^- Lab name:[^\r\n]*', "- Lab name: $LabName"

$ReadmeContent = $ReadmeContent -replace `
  '(?m)^- Description:[^\r\n]*', "- Description: $WorkloadLabel lab"

$ReadmeContent = $ReadmeContent -replace `
  '(?m)^- Environment:[^\r\n]*', "- Environment: $EnvironmentLabel"

$ReadmeContent = $ReadmeContent -replace `
  '(?m)^- Region:[^\r\n]*', "- Region: $RegionLabel"

$ReadmeContent = $ReadmeContent -replace `
  '(?m)^- Workload type:[^\r\n]*', "- Workload type: $WorkloadLabel"

$ReadmeContent = $ReadmeContent -replace `
  '(?m)^- Terraform Workspace:[^\r\n]*', "- Terraform Workspace: $WorkspaceName"

# 9. Prepare lab-specific YAML metadata
$LabConfigContent = Get-Content `
  -LiteralPath (Join-Path $ScaffoldPath "lab_conf.yaml") `
  -Raw -Encoding UTF8

$LabConfigContent = $LabConfigContent -replace `
  '(?m)^# Lab configuration for[^\r\n]*', "# Lab configuration for $LabName"

# 10. Display lab details
Write-Host ""
Write-Host "Lab name: $LabName"
Write-Host "Environment: $Environment"
Write-Host "Region: $Region"
Write-Host "Desktop type: $DesktopType"
Write-Host "Workspace: $WorkspaceName"
Write-Host "Working directory: $WorkingDirectory"
Write-Host "Environment config: $EnvironmentFile"
Write-Host "Region config: $RegionFile"
Write-Host ""

# 11. Dry run
if ($WhatIf) {
  Write-Host "DRY RUN: Lab would be created at $LabPath" `
    -ForegroundColor Yellow
  return
}

# 12. Create lab directories
New-Item -ItemType Directory -Path $LabRoot -Force | Out-Null
New-Item -ItemType Directory -Path $LabPath | Out-Null

# 13. Generate lab files
$GeneratedFiles = @{
  "terraform.tf" = $TerraformContent
  "locals.tf" = $LocalsContent
  "README.md" = $ReadmeContent
  "lab_conf.yaml" = $LabConfigContent
}

foreach ($File in $RequiredFiles) {
  $Destination = Join-Path $LabPath $File

  if ($File -in @("terraform.tf", "locals.tf", "README.md", "lab_conf.yaml")) {
    # New-Item writes UTF-8 without BOM and avoids
    # restricted .NET file-writing methods.
    New-Item `
      -ItemType File `
      -Path $Destination `
      -Value $GeneratedFiles[$File] |
      Out-Null
  } else {
    # Preserve the original scaffold file encoding.
    Copy-Item `
      -LiteralPath (Join-Path $ScaffoldPath $File) `
      -Destination $Destination
  }
}

# 14. Verify generated files
foreach ($File in $RequiredFiles) {
  if (-not (Test-Path (Join-Path $LabPath $File) -PathType Leaf)) {
    throw "Lab creation incomplete. Missing file: $File"
  }
}

Write-Host ""
Write-Host "Lab created successfully: $LabName" -ForegroundColor Green
Write-Host "Lab path: $LabPath"
Write-Host "Terraform workspace: $WorkspaceName"
Write-Host "Working directory: $WorkingDirectory"
