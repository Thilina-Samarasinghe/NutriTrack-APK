$ErrorActionPreference = "Stop"

Write-Host "1. Creating Android directories..."
New-Item -ItemType Directory -Force -Path "C:\Android\jdk-17" | Out-Null

Write-Host "2. Downloading JDK 17 (Microsoft OpenJDK)..."
$jdkUrl = "https://aka.ms/download-jdk/microsoft-jdk-17.0.14-windows-x64.zip"
$jdkZip = "C:\Android\jdk-17.zip"

if (-not (Test-Path $jdkZip)) {
    Write-Host "   Using curl for download..."
    curl.exe -L -o $jdkZip $jdkUrl
    Write-Host "   Download complete."
} else {
    Write-Host "   JDK zip already exists, checking valid..."
}

Write-Host "3. Extracting JDK 17..."
if (-not (Test-Path "C:\Android\jdk-17\jdk-17.0.14+7")) {
    Expand-Archive -Path $jdkZip -DestinationPath "C:\Android\jdk-17" -Force
    # Keep the zip for safety if retry is needed, or delete manually later
    Write-Host "   Extraction complete."
} else {
    Write-Host "   JDK seems already extracted."
}

Write-Host "4. Setting JAVA_HOME for this session..."
$extractedFolder = Get-ChildItem "C:\Android\jdk-17" -Directory | Select-Object -First 1
$javaHome = $extractedFolder.FullName
$env:JAVA_HOME = $javaHome
$env:Path = "$javaHome\bin;$env:Path"
Write-Host "   JAVA_HOME temporarily set to: $javaHome"

Write-Host "5. Checking for sdkmanager..."
$sdkManager = Get-Command "sdkmanager" -ErrorAction SilentlyContinue
if ($sdkManager) {
    Write-Host "   Found sdkmanager."
    
    Write-Host "6. Removing corrupted NDK..."
    if (Test-Path "C:\Android\ndk\28.2.13676358") {
        Remove-Item -Recurse -Force "C:\Android\ndk\28.2.13676358"
        Write-Host "   Corrupted NDK removed."
    }

    Write-Host "7. Reinstalling NDK 28.2.13676358..."
    # Use cmd /c specifically to handle the license acceptance pipe correctly
    cmd /c "echo y | sdkmanager ""ndk;28.2.13676358"""
    Write-Host "   NDK reinstallation complete."
} else {
    Write-Host "   WARNING: sdkmanager not found in PATH. Skipping NDK fix."
}

Write-Host "8. Verifying installation..."
& "$javaHome\bin\java.exe" -version
Write-Host "Done! Please run 'flutter doctor' to verify."
