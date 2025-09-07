# Generic PyInstaller Build Script
# Builds PyInstaller executable with optional code signing

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "app",
    
    [Parameter(Mandatory=$false)]
    [string]$PyInstallerDir = "pyinstaller",
    
    [Parameter(Mandatory=$false)]
    [string]$SpecFile = "main.spec",
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipClean = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipSigning = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$VerboseOutput = $false
)

$ErrorActionPreference = "Stop"

# Function for consistent messaging
function Write-BuildMessage {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] $Message" -ForegroundColor $Color
}

Write-BuildMessage "=====================================" -Color "Blue"
Write-BuildMessage "PyInstaller Build Script" -Color "Blue"
Write-BuildMessage "=====================================" -Color "Blue"

try {
    # Validate inputs
    if (-not (Test-Path $PyInstallerDir)) {
        throw "PyInstaller directory not found: $PyInstallerDir"
    }
    
    $specPath = Join-Path $PyInstallerDir $SpecFile
    if (-not (Test-Path $specPath)) {
        throw "PyInstaller spec file not found: $specPath"
    }
    
    Write-BuildMessage "Building PyInstaller executable for: $ProjectName" -Color "Green"
    Write-BuildMessage "PyInstaller directory: $PyInstallerDir" -Color "Cyan"
    Write-BuildMessage "Spec file: $SpecFile" -Color "Cyan"
    
    # Clean build artifacts if requested
    if (-not $SkipClean) {
        $buildDir = Join-Path $PyInstallerDir "build"
        $distDir = Join-Path $PyInstallerDir "dist"
        
        if (Test-Path $buildDir) {
            Write-BuildMessage "Cleaning build directory: $buildDir" -Color "Yellow"
            Remove-Item -Path $buildDir -Recurse -Force
        }
        
        if (Test-Path $distDir) {
            Write-BuildMessage "Cleaning dist directory: $distDir" -Color "Yellow"
            Remove-Item -Path $distDir -Recurse -Force
        }
    } else {
        Write-BuildMessage "Skipping clean (SkipClean flag set)" -Color "Yellow"
    }
    
    # Build with PyInstaller
    Write-BuildMessage "Running PyInstaller..." -Color "Yellow"
    
    Push-Location $PyInstallerDir
    try {
        $buildArgs = @("pyinstaller", "--clean", $SpecFile)
        
        if ($VerboseOutput) {
            Write-BuildMessage "Running: uv run $($buildArgs -join ' ')" -Color "Cyan"
        }
        
        uv run @buildArgs
        if ($LASTEXITCODE -ne 0) {
            throw "PyInstaller build failed with exit code: $LASTEXITCODE"
        }
        
        Write-BuildMessage "PyInstaller build completed successfully" -Color "Green"
    } finally {
        Pop-Location
    }
    
    # Verify output
    $exePath = Join-Path $PyInstallerDir "dist\$ProjectName\$ProjectName.exe"
    if (-not (Test-Path $exePath)) {
        throw "PyInstaller executable not found at: $exePath"
    }
    
    $exeSize = (Get-Item $exePath).Length / 1MB
    Write-BuildMessage "Executable created: $([math]::Round($exeSize, 2)) MB" -Color "Green"
    
    # Code signing (optional)
    if (-not $SkipSigning -and (Test-Path "sign_executable.ps1")) {
        Write-BuildMessage "Checking executable signature..." -Color "Yellow"
        $signature = Get-AuthenticodeSignature -FilePath $exePath
        
        if ($signature.Status -ne "Valid") {
            Write-BuildMessage "Signing executable..." -Color "Cyan"
            & ".\sign_executable.ps1" -ExecutablePath $exePath
            
            if ($LASTEXITCODE -eq 0) {
                Write-BuildMessage "✓ Executable signed successfully" -Color "Green"
            } else {
                Write-BuildMessage "Warning: Signing failed, but continuing..." -Color "Yellow"
            }
        } else {
            Write-BuildMessage "✓ Executable already signed" -Color "Cyan"
        }
    } elseif ($SkipSigning) {
        Write-BuildMessage "⏭️ Skipping code signing (SkipSigning flag set)" -Color "Yellow"
    } else {
        Write-BuildMessage "⏭️ No signing script found (sign_executable.ps1)" -Color "Yellow"
    }
    
    Write-BuildMessage "=====================================" -Color "Blue"
    Write-BuildMessage "PyInstaller build completed successfully!" -Color "Green"
    Write-BuildMessage "Output: $exePath" -Color "Cyan"
    Write-BuildMessage "=====================================" -Color "Blue"
    
} catch {
    Write-BuildMessage "=====================================" -Color "Red"
    Write-BuildMessage "PyInstaller build failed!" -Color "Red"
    Write-BuildMessage "Error: $($_.Exception.Message)" -Color "Red"
    Write-BuildMessage "=====================================" -Color "Red"
    exit 1
}
