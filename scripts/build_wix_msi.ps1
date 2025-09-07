# Generic WiX MSI Build Script
# Builds WiX MSI installer with optional code signing

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectName = "app",
    
    [Parameter(Mandatory=$false)]
    [string]$CompanyName = "Your Company",
    
    [Parameter(Mandatory=$false)]
    [string]$ApplicationName = "Your Application",
    
    [Parameter(Mandatory=$false)]
    [string]$PyInstallerDist = "pyinstaller\dist",
    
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
Write-BuildMessage "WiX MSI Build Script" -Color "Blue"
Write-BuildMessage "=====================================" -Color "Blue"

try {
    # Validate inputs
    $distPath = Join-Path $PyInstallerDist $ProjectName
    if (-not (Test-Path $distPath)) {
        throw "PyInstaller distribution not found at: $distPath`nPlease run PyInstaller build first."
    }
    
    $internalPath = Join-Path $distPath "_internal"
    if (-not (Test-Path $internalPath)) {
        throw "_internal folder not found at: $internalPath"
    }
    
    Write-BuildMessage "Building MSI installer for: $ApplicationName" -Color "Green"
    Write-BuildMessage "Company: $CompanyName" -Color "Cyan"
    Write-BuildMessage "PyInstaller distribution: $distPath" -Color "Cyan"
    
    # Sign the main executable first (if not already signed)
    $mainExe = Join-Path $distPath "$ProjectName.exe"
    if ((Test-Path $mainExe) -and (Test-Path "sign_executable.ps1") -and (-not $SkipSigning)) {
        Write-BuildMessage "Checking executable signature..." -Color "Yellow"
        $signature = Get-AuthenticodeSignature -FilePath $mainExe
        if ($signature.Status -ne "Valid") {
            Write-BuildMessage "Signing PyInstaller executable..." -Color "Cyan"
            & ".\sign_executable.ps1" -ExecutablePath $mainExe
            if ($LASTEXITCODE -eq 0) {
                Write-BuildMessage "✓ PyInstaller executable signed successfully" -Color "Green"
            } else {
                Write-BuildMessage "Warning: Executable signing failed, but continuing..." -Color "Yellow"
            }
        } else {
            Write-BuildMessage "✓ PyInstaller executable already signed" -Color "Cyan"
        }
    } elseif ($SkipSigning) {
        Write-BuildMessage "⏭️ Skipping executable signing (SkipSigning flag set)" -Color "Yellow"
    }
    
    # Get all files in _internal directory for MSI packaging
    Write-BuildMessage "Analyzing PyInstaller distribution..." -Color "Yellow"
    $internalFiles = Get-ChildItem -Path $internalPath -Recurse -File
    Write-BuildMessage "Found $($internalFiles.Count) files in _internal directory" -Color "Green"
    
    # Get unique directories for hierarchical structure
    $directories = @{}
    $internalFiles | ForEach-Object {
        $relativePath = $_.FullName.Replace((Resolve-Path $internalPath).Path + "\", "")
        $dirPath = Split-Path $relativePath -Parent
        if ($dirPath -and $dirPath -ne ".") {
            $directories[$dirPath] = $true
        }
    }
    
    Write-BuildMessage "Found $($directories.Count) unique directories" -Color "Green"
    
    # Build hierarchical directory structure
    $dirTree = @{}
    foreach ($dir in $directories.Keys) {
        $dirParts = $dir.Split('\')
        $currentNode = $dirTree
        
        for ($i = 0; $i -lt $dirParts.Length; $i++) {
            $part = $dirParts[$i]
            if (-not $currentNode.ContainsKey($part)) {
                $currentNode[$part] = @{}
            }
            $currentNode = $currentNode[$part]
        }
    }
    
    # Function to generate nested directory XML
    function New-DirectoryXml {
        param(
            [hashtable]$node,
            [string]$currentPath = "",
            [int]$indent = 1
        )
        
        $xml = ""
        $indentStr = "  " * $indent
        
        foreach ($name in ($node.Keys | Sort-Object)) {
            $currentFullPath = if ($currentPath) { "$currentPath\$name" } else { $name }
            $safeId = "Dir_" + ($currentFullPath -replace '[\\\/\-\.]', '_' -replace '[^a-zA-Z0-9_]', '')
            
            if ($node[$name].Count -gt 0) {
                $xml += "$indentStr<Directory Id=`"$safeId`" Name=`"$name`">`n"
                $xml += New-DirectoryXml -node $node[$name] -currentPath $currentFullPath -indent ($indent + 1)
                $xml += "$indentStr</Directory>`n"
            } else {
                $xml += "$indentStr<Directory Id=`"$safeId`" Name=`"$name`" />`n"
            }
        }
        return $xml
    }
    
    Write-BuildMessage "Generating hierarchical directory structure..." -Color "Yellow"
    $directoryXml = New-DirectoryXml -node $dirTree
    
    # Generate component XML for all _internal files
    $componentXml = @"
  <!-- Directory structure for _internal files -->
  <Fragment>
    <DirectoryRef Id="INTERNALFOLDER">
$directoryXml    </DirectoryRef>
  </Fragment>

  <!-- File components for all _internal files -->
  <Fragment>
    <ComponentGroup Id="InternalFilesGroup">
"@
    
    $componentIndex = 1
    foreach ($file in $internalFiles) {
        $relativePath = $file.FullName.Replace((Resolve-Path $internalPath).Path + "\", "")
        $dirPath = Split-Path $relativePath -Parent
        $fileName = Split-Path $relativePath -Leaf
        
        # Determine the directory ID for this file based on the hierarchical structure
        $directoryId = "INTERNALFOLDER"
        if ($dirPath -and $dirPath -ne ".") {
            # Use the same directory ID generation logic as the Generate-DirectoryXml function
            $cleanPath = $dirPath -replace '[\\\/\-\.]', '_' -replace '[^a-zA-Z0-9_]', ''
            $directoryId = "Dir_$cleanPath"
        }
        
        $fileId = "File_$componentIndex"
        $componentId = "Comp_$componentIndex"
        $guid = [System.Guid]::NewGuid().ToString().ToUpper()
        
        $componentXml += @"
      <Component Id="$componentId" Guid="$guid" Directory="$directoryId">
        <File Id="$fileId" Source="$($file.FullName.Replace((Get-Location).Path + "\", ""))" />
      </Component>
"@
        $componentIndex++
    }
    
    $componentXml += @"
    </ComponentGroup>
  </Fragment>
"@
    
    Write-BuildMessage "Generated XML for $($internalFiles.Count) components" -Color "Green"
    
    # Generate unique UpgradeCode for this project
    $upgradeCode = [guid]::NewGuid().ToString().ToUpper()
    Write-BuildMessage "Generated unique UpgradeCode: $upgradeCode" -Color "Cyan"
    
    # Get version from Python package
    $version = "1.0.0"
    if (Test-Path "pyproject.toml") {
        $versionMatch = Get-Content "pyproject.toml" | Select-String 'version = "([^"]+)"'
        if ($versionMatch) {
            $version = $versionMatch.Matches[0].Groups[1].Value
        }
    }
    Write-BuildMessage "Using version: $version" -Color "Green"
    
    # Create WiX source file
    $wxsContent = @"
<?xml version="1.0" encoding="UTF-8"?>
<Wix xmlns="http://wixtoolset.org/schemas/v4/wxs">
  
  <!-- Package Definition for WiX v6 -->
  <Package Name="$ApplicationName" Language="1033" Version="$version" Manufacturer="$CompanyName" UpgradeCode="$upgradeCode" InstallerVersion="500" Compressed="yes" Scope="perUser">
    
    <!-- Media Definition -->
    <Media Id="1" Cabinet="$ProjectName.cab" EmbedCab="yes" />
    
    <!-- Upgrade Rules -->
    <MajorUpgrade DowngradeErrorMessage="A newer version of $ApplicationName is already installed." />
    
    <!-- Properties for per-user installation -->
    <Property Id="MSIINSTALLPERUSER" Value="1" />
    
    <!-- Directory Structure -->
    <StandardDirectory Id="LocalAppDataFolder">
      <Directory Id="CompanyFolder" Name="$CompanyName">
        <Directory Id="INSTALLFOLDER" Name="$ApplicationName">
          <Directory Id="INTERNALFOLDER" Name="_internal" />
        </Directory>
      </Directory>
    </StandardDirectory>

    <!-- Start Menu Directory -->
    <StandardDirectory Id="ProgramMenuFolder">
      <Directory Id="ProgramMenuDir" Name="$ApplicationName" />
    </StandardDirectory>

    <!-- Desktop Directory -->
    <StandardDirectory Id="DesktopFolder" />
    
    <!-- Main Executable Component -->
    <Component Id="MainExecutableComponent" Directory="INSTALLFOLDER" Guid="$(New-Guid)">
      <File Id="MainExecutable" Source="$mainExe" KeyPath="yes" />
      
      <!-- Desktop Shortcut -->
      <Shortcut Id="DesktopShortcut"
                Directory="DesktopFolder"
                Name="$ApplicationName"
                Description="$ApplicationName"
                Target="[INSTALLFOLDER]$ProjectName.exe"
                WorkingDirectory="INSTALLFOLDER" />
                
      <!-- Start Menu Shortcut -->
      <Shortcut Id="StartMenuShortcut"
                Directory="ProgramMenuDir"
                Name="$ApplicationName"
                Description="$ApplicationName"
                Target="[INSTALLFOLDER]$ProjectName.exe"
                WorkingDirectory="INSTALLFOLDER" />
    </Component>

    <!-- Features -->
    <Feature Id="ProductFeature" Title="$ApplicationName" Level="1">
      <ComponentRef Id="MainExecutableComponent" />
      <ComponentGroupRef Id="InternalFilesGroup" />
    </Feature>
  </Package>

$componentXml
</Wix>
"@

    # Write WiX source file
    $wxsFile = "$ProjectName-installer.wxs"
    $wxsContent | Out-File -FilePath $wxsFile -Encoding UTF8
    Write-BuildMessage "Generated WiX source: $wxsFile" -Color "Green"
    
    # Build MSI with WiX
    Write-BuildMessage "Building MSI with WiX..." -Color "Yellow"
    $msiFile = "$ProjectName-installer.msi"
    
    $buildArgs = @(
        "build", $wxsFile,
        "-ext", "WixToolset.UI.wixext",
        "-out", $msiFile
    )
    
    if ($VerboseOutput) {
        Write-BuildMessage "Running: wix $($buildArgs -join ' ')" -Color "Cyan"
    }
    
    $wixOutput = & "wix" @buildArgs 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-BuildMessage "[SUCCESS] MSI created successfully: $msiFile" -Color "Green"
        
        if (Test-Path $msiFile) {
            $fileSize = (Get-Item $msiFile).Length / 1MB
            Write-BuildMessage "MSI size: $([math]::Round($fileSize, 2)) MB" -Color "Green"
            
            # Sign the MSI if signing script exists
            if ((Test-Path "sign_executable.ps1") -and (-not $SkipSigning)) {
                Write-BuildMessage "Signing MSI..." -Color "Cyan"
                & ".\sign_executable.ps1" -ExecutablePath $msiFile
                if ($LASTEXITCODE -ne 0) {
                    Write-BuildMessage "Warning: MSI signing failed, but installer was created successfully" -Color "Yellow"
                }
            } elseif ($SkipSigning) {
                Write-BuildMessage "⏭️ Skipping MSI signing (SkipSigning flag set)" -Color "Yellow"
            }
            
            Write-BuildMessage "=====================================" -Color "Blue"
            Write-BuildMessage "MSI build completed successfully!" -Color "Green"
            Write-BuildMessage "Output: $msiFile" -Color "Cyan"
            Write-BuildMessage "Test with: msiexec /i $msiFile /l*v install.log" -Color "Cyan"
            Write-BuildMessage "=====================================" -Color "Blue"
        }
    } else {
        throw "WiX build failed with exit code: $LASTEXITCODE`n$wixOutput"
    }
    
} catch {
    Write-BuildMessage "=====================================" -Color "Red"
    Write-BuildMessage "MSI build failed!" -Color "Red"
    Write-BuildMessage "Error: $($_.Exception.Message)" -Color "Red"
    Write-BuildMessage "=====================================" -Color "Red"
    exit 1
}
