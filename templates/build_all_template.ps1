# {{PROJECT_DISPLAY_NAME}} Build Script
# Project-specific orchestrator using generic build components

param(
    [Parameter(Mandatory=$false)]
    [switch]$SkipPrereqs = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipSync = $false,
    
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
Write-BuildMessage "{{PROJECT_DISPLAY_NAME}} Build" -Color "Blue"
Write-BuildMessage "=====================================" -Color "Blue"

try {
    # PROJECT-SPECIFIC CONFIGURATION - CUSTOMIZE THESE VALUES
    $projectName = "{{PROJECT_NAME}}"           # e.g., "myapp"
    $companyName = "{{COMPANY_NAME}}"           # e.g., "Your Company"
    $applicationName = "{{APPLICATION_NAME}}"   # e.g., "My Application"
    $pyInstallerDir = "{{PYINSTALLER_DIR}}"     # e.g., "pyinstaller" or "build"
    $specFile = "{{SPEC_FILE}}"                 # e.g., "main.spec" or "app.spec"
    
    Write-BuildMessage "Building project: $applicationName" -Color "Green"
    Write-BuildMessage "Company: $companyName" -Color "Cyan"
    Write-BuildMessage "Project identifier: $projectName" -Color "Cyan"
    
    # Step 1: Prerequisites check (optional)
    if (-not $SkipPrereqs) {
        Write-BuildMessage "Step 1: Checking prerequisites..." -Color "Yellow"
        
        if (Test-Path "check_build_prereqs.ps1") {
            & ".\check_build_prereqs.ps1"
            if ($LASTEXITCODE -ne 0) {
                throw "Prerequisites check failed"
            }
            Write-BuildMessage "✓ Prerequisites check passed" -Color "Green"
        } else {
            Write-BuildMessage "⏭️ Prerequisites script not found, skipping..." -Color "Yellow"
        }
    } else {
        Write-BuildMessage "⏭️ Skipping prerequisites check (SkipPrereqs flag set)" -Color "Yellow"
    }
    
    # Step 2: Dependency synchronization (optional)
    if (-not $SkipSync) {
        Write-BuildMessage "Step 2: Synchronizing dependencies..." -Color "Yellow"
        
        # CUSTOMIZE: Choose your dependency manager
        if (Get-Command "uv" -ErrorAction SilentlyContinue) {
            & uv sync
            if ($LASTEXITCODE -ne 0) {
                throw "UV dependency sync failed"
            }
            Write-BuildMessage "✓ Dependencies synchronized" -Color "Green"
        } elseif (Get-Command "pip" -ErrorAction SilentlyContinue) {
            # Alternative: use pip install -r requirements.txt
            & pip install -r requirements.txt
            if ($LASTEXITCODE -ne 0) {
                throw "Pip install failed"
            }
            Write-BuildMessage "✓ Dependencies synchronized" -Color "Green"
        } else {
            Write-BuildMessage "⚠️ No dependency manager found, skipping dependency sync" -Color "Yellow"
        }
    } else {
        Write-BuildMessage "⏭️ Skipping dependency sync (SkipSync flag set)" -Color "Yellow"
    }
    
    # Step 2.5: Create version file (required for PyInstaller)
    Write-BuildMessage "Step 2.5: Creating version file..." -Color "Yellow"
    
    if (Test-Path "create_version_file.py") {
        & uv run python create_version_file.py
        if ($LASTEXITCODE -ne 0) {
            throw "Version file creation failed"
        }
        Write-BuildMessage "✓ Version file created successfully" -Color "Green"
    } else {
        Write-BuildMessage "⚠️ create_version_file.py not found, skipping..." -Color "Yellow"
    }
    
    # Step 3: Build PyInstaller executable
    Write-BuildMessage "Step 3: Building PyInstaller executable..." -Color "Yellow"
    
    $pyInstallerArgs = @{
        ProjectName = $projectName
        PyInstallerDir = $pyInstallerDir
        SpecFile = $specFile
    }
    
    if ($SkipClean) { $pyInstallerArgs.SkipClean = $true }
    if ($SkipSigning) { $pyInstallerArgs.SkipSigning = $true }
    if ($VerboseOutput) { $pyInstallerArgs.VerboseOutput = $true }
    
    & ".\build_pyinstaller_exe.ps1" @pyInstallerArgs
    if ($LASTEXITCODE -ne 0) {
        throw "PyInstaller build failed"
    }
    Write-BuildMessage "✓ PyInstaller executable built successfully" -Color "Green"
    
    # Step 4: Build WiX MSI installer
    Write-BuildMessage "Step 4: Building WiX MSI installer..." -Color "Yellow"
    
    $msiArgs = @{
        ProjectName = $projectName
        CompanyName = $companyName
        ApplicationName = $applicationName
        PyInstallerDist = "$pyInstallerDir\dist"
    }
    
    if ($SkipSigning) { $msiArgs.SkipSigning = $true }
    if ($VerboseOutput) { $msiArgs.VerboseOutput = $true }
    
    & ".\build_wix_msi.ps1" @msiArgs
    if ($LASTEXITCODE -ne 0) {
        throw "WiX MSI build failed"
    }
    Write-BuildMessage "✓ MSI installer built successfully" -Color "Green"
    
    # Step 5: Build completion summary
    Write-BuildMessage "=====================================" -Color "Blue"
    Write-BuildMessage "BUILD COMPLETED SUCCESSFULLY!" -Color "Green"
    Write-BuildMessage "=====================================" -Color "Blue"
    
    # Show output files
    $exePath = "$pyInstallerDir\dist\$projectName\$projectName.exe"
    $msiPath = "$projectName-installer.msi"
    
    if (Test-Path $exePath) {
        $exeSize = (Get-Item $exePath).Length / 1MB
        Write-BuildMessage "PyInstaller executable: $exePath ($([math]::Round($exeSize, 2)) MB)" -Color "Cyan"
    }
    
    if (Test-Path $msiPath) {
        $msiSize = (Get-Item $msiPath).Length / 1MB
        Write-BuildMessage "MSI installer: $msiPath ($([math]::Round($msiSize, 2)) MB)" -Color "Cyan"
    }
    
    Write-BuildMessage "" -Color "White"
    Write-BuildMessage "Test commands:" -Color "Yellow"
    Write-BuildMessage "  Direct run: $exePath" -Color "Cyan"
    Write-BuildMessage "  Install MSI: msiexec /i $msiPath /l*v install.log" -Color "Cyan"
    Write-BuildMessage "" -Color "White"
    
} catch {
    Write-BuildMessage "=====================================" -Color "Red"
    Write-BuildMessage "BUILD FAILED!" -Color "Red"
    Write-BuildMessage "Error: $($_.Exception.Message)" -Color "Red"
    Write-BuildMessage "=====================================" -Color "Red"
    exit 1
}
