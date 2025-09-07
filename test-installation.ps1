# Quick Test Script for Build System Installation
# This script validates that the installation was successful

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectPath
)

Write-Host "Testing Build System Installation" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green
Write-Host "Project Path: $ProjectPath" -ForegroundColor Yellow

$requiredFiles = @(
    "build_all.ps1",
    "create_version_file.py", 
    "build_pyinstaller_exe.ps1",
    "build_wix_msi.ps1",
    "sign_executable.ps1"
)

$missingFiles = @()
$foundFiles = @()

foreach ($file in $requiredFiles) {
    $fullPath = Join-Path $ProjectPath $file
    if (Test-Path $fullPath) {
        $foundFiles += $file
        Write-Host "✅ Found: $file" -ForegroundColor Green
    } else {
        $missingFiles += $file
        Write-Host "❌ Missing: $file" -ForegroundColor Red
    }
}

Write-Host "`nInstallation Summary:" -ForegroundColor Yellow
Write-Host "✅ Found: $($foundFiles.Count) files" -ForegroundColor Green
if ($missingFiles.Count -gt 0) {
    Write-Host "❌ Missing: $($missingFiles.Count) files" -ForegroundColor Red
    Write-Host "`nMissing files:" -ForegroundColor Red
    $missingFiles | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host "`nInstallation appears incomplete. Please run install-build-system.ps1 again." -ForegroundColor Yellow
    exit 1
} else {
    Write-Host "`n🎉 Installation appears successful!" -ForegroundColor Green
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Create your PyInstaller spec file (manually)" -ForegroundColor Cyan
    Write-Host "2. Test the build: .\build_all.ps1" -ForegroundColor Cyan
    Write-Host "3. Check the setup guide for project-specific customizations" -ForegroundColor Cyan
}
