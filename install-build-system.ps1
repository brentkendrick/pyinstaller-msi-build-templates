# Python Build System Template Installer
# Installs modular PyInstaller + WiX MSI build system into target project

param(
    [Parameter(Mandatory=$true)]
    [string]$DestinationPath,
    
    [Parameter(Mandatory=$false)]
    [switch]$OverwriteExisting = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipQuickSetup = $false
)

$ErrorActionPreference = "Stop"

function Write-InstallMessage {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host "🚀 $Message" -ForegroundColor $Color
}

Write-InstallMessage "Python Build System Template Installer" -Color "Green"
Write-InstallMessage "=======================================" -Color "Green"

# Validate destination
if (-not (Test-Path $DestinationPath)) {
    throw "Destination path does not exist: $DestinationPath"
}

Write-InstallMessage "Installing build system to: $DestinationPath" -Color "Cyan"

# Check if files already exist
$existingFiles = @()
$filesToCheck = @(
    "build_all.ps1",
    "build_pyinstaller_exe.ps1", 
    "build_wix_msi.ps1",
    "sign_executable.ps1",
    "create_version_file.py"
)

foreach ($file in $filesToCheck) {
    $targetPath = Join-Path $DestinationPath $file
    if (Test-Path $targetPath) {
        $existingFiles += $file
    }
}

if ($existingFiles.Count -gt 0 -and -not $OverwriteExisting) {
    Write-InstallMessage "⚠️ The following files already exist in the destination:" -Color "Yellow"
    foreach ($file in $existingFiles) {
        Write-InstallMessage "    - $file" -Color "Yellow"
    }
    Write-InstallMessage "" -Color "White"
    Write-InstallMessage "Use -OverwriteExisting to replace existing files" -Color "Yellow"
    Write-InstallMessage "Or manually backup/remove existing files first" -Color "Yellow"
    exit 1
}

if ($existingFiles.Count -gt 0) {
    Write-InstallMessage "⚠️ Overwriting existing files..." -Color "Yellow"
}

Write-InstallMessage "Step 1: Copying generic build scripts..." -Color "Cyan"

# Copy generic scripts (use as-is)
$scriptsSource = Join-Path $PSScriptRoot "scripts"
$genericScripts = @(
    "build_pyinstaller_exe.ps1",
    "build_wix_msi.ps1", 
    "sign_executable.ps1"
)

foreach ($script in $genericScripts) {
    $sourcePath = Join-Path $scriptsSource $script
    $destPath = Join-Path $DestinationPath $script
    
    if (Test-Path $sourcePath) {
        Copy-Item -Path $sourcePath -Destination $destPath -Force
        Write-InstallMessage "  ✓ Installed $script" -Color "Gray"
    } else {
        Write-InstallMessage "  ⚠️ Warning: $script not found in template" -Color "Yellow"
    }
}

Write-InstallMessage "Step 2: Installing template files..." -Color "Cyan"

# Copy template files (need customization)
$templatesSource = Join-Path $PSScriptRoot "templates"

# Copy build_all template
$buildAllTemplate = Join-Path $templatesSource "build_all_template.ps1"
$buildAllDest = Join-Path $DestinationPath "build_all.ps1"
if (Test-Path $buildAllTemplate) {
    Copy-Item -Path $buildAllTemplate -Destination $buildAllDest -Force
    Write-InstallMessage "  ✓ Installed build_all.ps1 (from template)" -Color "Gray"
} else {
    Write-InstallMessage "  ⚠️ Warning: build_all_template.ps1 not found" -Color "Yellow"
}

# Copy version file template
$versionTemplate = Join-Path $templatesSource "create_version_file_template.py"
$versionDest = Join-Path $DestinationPath "create_version_file.py"
if (Test-Path $versionTemplate) {
    Copy-Item -Path $versionTemplate -Destination $versionDest -Force
    Write-InstallMessage "  ✓ Installed create_version_file.py (from template)" -Color "Gray"
} else {
    Write-InstallMessage "  ⚠️ Warning: create_version_file_template.py not found" -Color "Yellow"
}

# Copy setup guide
$setupGuide = Join-Path $templatesSource "setup-guide.md"
$setupGuideDest = Join-Path $DestinationPath "BUILD_SYSTEM_GUIDE.md"
if (Test-Path $setupGuide) {
    Copy-Item -Path $setupGuide -Destination $setupGuideDest -Force
    Write-InstallMessage "  ✓ Installed BUILD_SYSTEM_GUIDE.md" -Color "Gray"
} else {
    Write-InstallMessage "  ⚠️ Warning: setup-guide.md not found" -Color "Yellow"
}

Write-InstallMessage "✅ Build system files installed successfully!" -Color "Green"

# Quick setup option
if (-not $SkipQuickSetup) {
    Write-InstallMessage "" -Color "White"
    Write-InstallMessage "🔧 Quick Setup Option" -Color "Yellow"
    Write-InstallMessage "Would you like to customize the template files now? (Y/N)" -Color "Yellow"
    
    $response = Read-Host
    if ($response -match "^[Yy]") {
        Write-InstallMessage "" -Color "White"
        Write-InstallMessage "Please provide the following information:" -Color "Cyan"
        
        $projectName = Read-Host "Project name (e.g., 'myapp')"
        $companyName = Read-Host "Company name (e.g., 'My Company')"
        $applicationName = Read-Host "Application display name (e.g., 'My Application')"
        $fileDescription = Read-Host "File description (or press Enter for default)"
        
        if ([string]::IsNullOrWhiteSpace($fileDescription)) {
            $fileDescription = "$applicationName - Built with modular build system"
        }
        
        $currentYear = (Get-Date).Year.ToString()
        
        Write-InstallMessage "Customizing templates..." -Color "Cyan"
        
        # Customize build_all.ps1
        if (Test-Path $buildAllDest) {
            $content = Get-Content $buildAllDest -Raw
            $content = $content -replace '\{\{PROJECT_NAME\}\}', $projectName
            $content = $content -replace '\{\{COMPANY_NAME\}\}', $companyName  
            $content = $content -replace '\{\{APPLICATION_NAME\}\}', $applicationName
            $content = $content -replace '\{\{PROJECT_DISPLAY_NAME\}\}', $applicationName
            $content = $content -replace '\{\{PYINSTALLER_DIR\}\}', 'pyinstaller'
            $content = $content -replace '\{\{SPEC_FILE\}\}', 'main.spec'
            $content | Out-File $buildAllDest -Encoding UTF8
            Write-InstallMessage "  ✓ Customized build_all.ps1" -Color "Gray"
        }
        
        # Customize create_version_file.py
        if (Test-Path $versionDest) {
            $content = Get-Content $versionDest -Raw
            $content = $content -replace '\{\{COMPANY_NAME\}\}', $companyName
            $content = $content -replace '\{\{FILE_DESCRIPTION\}\}', $fileDescription
            $content = $content -replace '\{\{PROJECT_NAME\}\}', $projectName
            $content = $content -replace '\{\{CURRENT_YEAR\}\}', $currentYear
            $content | Out-File $versionDest -Encoding UTF8
            Write-InstallMessage "  ✓ Customized create_version_file.py" -Color "Gray"
        }
        
        Write-InstallMessage "✅ Templates customized successfully!" -Color "Green"
    }
}

Write-InstallMessage "" -Color "White"
Write-InstallMessage "🎉 Installation Complete!" -Color "Green"
Write-InstallMessage "=============================" -Color "Green"
Write-InstallMessage "" -Color "White"
Write-InstallMessage "Next steps:" -Color "Yellow"
Write-InstallMessage "  1. Create your pyinstaller/main.spec file manually" -Color "Cyan"
Write-InstallMessage "  2. Review BUILD_SYSTEM_GUIDE.md for detailed instructions" -Color "Cyan"
Write-InstallMessage "  3. Test the build system: .\build_all.ps1" -Color "Cyan"
Write-InstallMessage "" -Color "White"
Write-InstallMessage "For help customizing templates, see BUILD_SYSTEM_GUIDE.md" -Color "Gray"
