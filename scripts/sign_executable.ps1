# Code signing script for fpconvert executable and MSI installer
param(
    [Parameter(Mandatory=$false)]
    [string]$ExecutablePath,
    
    [Parameter(Mandatory=$false)]
    [string]$CertificateThumbprint = "YOUR_CERTIFICATE_THUMBPRINT_HERE"
)

Write-Host "fpconvert Code Signing Script" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green

# Auto-detect executable if not provided
if (-not $ExecutablePath) {
    Write-Host "Auto-detecting fpconvert executable..." -ForegroundColor Yellow
    
    $onefilePath = "pyinstaller\dist\fpconvert.exe"
    $onefolderPath = "pyinstaller\dist\fpconvert\fpconvert.exe"
    
    if (Test-Path $onefilePath) {
        $ExecutablePath = $onefilePath
        Write-Host "[SUCCESS] Found onefile build: $ExecutablePath" -ForegroundColor Green
    } elseif (Test-Path $onefolderPath) {
        $ExecutablePath = $onefolderPath
        Write-Host "[SUCCESS] Found onefolder build: $ExecutablePath" -ForegroundColor Green
    } else {
        Write-Error "Could not find fpconvert executable in expected locations:"
        Write-Host "  Onefile:   $onefilePath"
        Write-Host "  Onefolder: $onefolderPath"
        Write-Host ""
        Write-Host "Please run PyInstaller first or specify the executable path with -ExecutablePath"
        exit 1
    }
} else {
    Write-Host "Using specified executable path: $ExecutablePath" -ForegroundColor Cyan
}

# Check if the executable exists
if (-not (Test-Path $ExecutablePath)) {
    Write-Error "Executable not found at: $ExecutablePath"
    exit 1
}

# Check if signtool is available
$signtool = Get-Command "signtool.exe" -ErrorAction SilentlyContinue
if (-not $signtool) {
    Write-Warning "signtool.exe not found in PATH. Please install Windows SDK."
    Write-Warning "Signing will be skipped."
    exit 0
}

Write-Host "Attempting to sign: $ExecutablePath" -ForegroundColor Yellow

# Check current signature status
$currentSignature = Get-AuthenticodeSignature -FilePath $ExecutablePath
Write-Host "Current signature status: $($currentSignature.Status)"

if ($currentSignature.Status -eq "Valid") {
    Write-Host "[INFO] File is already signed with a valid signature" -ForegroundColor Green
    Write-Host "Certificate Subject: $($currentSignature.SignerCertificate.Subject)"
    Write-Host "Certificate Issuer: $($currentSignature.SignerCertificate.Issuer)"
    
    # Ask if user wants to re-sign
    $response = Read-Host "Re-sign the file anyway? (y/N)"
    if ($response.ToLower() -ne "y") {
        Write-Host "Skipping signing - file already has valid signature" -ForegroundColor Yellow
        exit 0
    }
}

Write-Host "Attempting to sign: $ExecutablePath" -ForegroundColor Yellow

# Try to find certificates in the certificate store
$certs = Get-ChildItem -Path "Cert:\CurrentUser\My" | Where-Object { $_.HasPrivateKey -eq $true }
$validCerts = $certs | Where-Object { $_.NotAfter -gt (Get-Date) }

if ($validCerts.Count -eq 0) {
    Write-Warning "No valid code signing certificates found in CurrentUser\My store."
    Write-Warning "Please install a code signing certificate or update the CertificateThumbprint parameter."
    exit 0
}

Write-Host "Found $($validCerts.Count) valid certificate(s)" -ForegroundColor Green

# Use the first valid certificate or the specified thumbprint
$selectedCert = $null
if ($CertificateThumbprint -ne "YOUR_CERTIFICATE_THUMBPRINT_HERE") {
    $selectedCert = $validCerts | Where-Object { $_.Thumbprint -eq $CertificateThumbprint }
    if (-not $selectedCert) {
        Write-Warning "Certificate with thumbprint $CertificateThumbprint not found."
        Write-Warning "Using first available certificate instead."
        $selectedCert = $validCerts[0]
    }
} else {
    $selectedCert = $validCerts[0]
}

Write-Host "Using certificate: $($selectedCert.Subject)" -ForegroundColor Cyan
Write-Host "Thumbprint: $($selectedCert.Thumbprint)"

# Sign the executable with DigiCert legacy timestamp for Windows 10 compatibility
Write-Host "Signing executable..." -ForegroundColor Yellow

$signArgs = @(
    "sign",
    "/sha1", $selectedCert.Thumbprint,
    "/fd", "SHA256",  # Add file digest algorithm
    "/t", "http://timestamp.digicert.com",  # DigiCert legacy timestamp
    "/v",  # Verbose output
    $ExecutablePath
)

Write-Host "Running: signtool.exe $($signArgs -join ' ')" -ForegroundColor Gray

try {
    & signtool.exe @signArgs
    $signExitCode = $LASTEXITCODE
    
    if ($signExitCode -eq 0) {
        Write-Host "[SUCCESS] File signed successfully!" -ForegroundColor Green
        
        # Verify the signature
        $newSignature = Get-AuthenticodeSignature -FilePath $ExecutablePath
        Write-Host "New signature status: $($newSignature.Status)" -ForegroundColor Green
        
        if ($newSignature.Status -eq "Valid") {
            Write-Host "✅ Signature verification passed" -ForegroundColor Green
        } else {
            Write-Warning "⚠️ Signature verification failed: $($newSignature.Status)"
        }
        
        exit 0
    } else {
        Write-Error "Signing failed with exit code: $signExitCode"
        exit $signExitCode
    }
} catch {
    Write-Error "Exception during signing: $_"
    exit 1
}
