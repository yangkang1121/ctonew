# Claude Code Git Bash Quick Setup Script for Windows
# This script automatically finds and configures Git Bash for Claude Code

Write-Host "`n=================================" -ForegroundColor Cyan
Write-Host "Claude Code Git Bash Quick Setup" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Check if running as administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "⚠ Note: Not running as Administrator" -ForegroundColor Yellow
    Write-Host "  This script can still set user-level environment variables." -ForegroundColor Gray
    Write-Host "  For system-wide configuration, run PowerShell as Administrator." -ForegroundColor Gray
    Write-Host ""
}

# Step 1: Search for bash.exe
Write-Host "[1] Searching for Git Bash installation..." -ForegroundColor Yellow

$searchPaths = @(
    "C:\Program Files\Git\bin\bash.exe",
    "C:\Program Files (x86)\Git\bin\bash.exe",
    "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe",
    "$env:ProgramFiles\Git\bin\bash.exe"
)

if ($env:ProgramFiles_x86) {
    $searchPaths += "$env:ProgramFiles_x86\Git\bin\bash.exe"
}

$foundPaths = @()
foreach ($path in $searchPaths) {
    if (Test-Path $path) {
        $foundPaths += $path
        Write-Host "  ✓ Found: $path" -ForegroundColor Green
    }
}

# Additional deep search if nothing found
if ($foundPaths.Count -eq 0) {
    Write-Host "  Performing deep search (this may take a moment)..." -ForegroundColor Gray
    
    $drivePaths = @("C:\Program Files", "C:\Program Files (x86)", $env:LOCALAPPDATA)
    foreach ($drivePath in $drivePaths) {
        if (Test-Path $drivePath) {
            try {
                $found = Get-ChildItem -Path $drivePath -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | 
                         Where-Object { $_.FullName -like "*\Git\bin\bash.exe" } | 
                         Select-Object -First 1
                
                if ($found) {
                    $foundPaths += $found.FullName
                    Write-Host "  ✓ Found: $($found.FullName)" -ForegroundColor Green
                    break
                }
            } catch {
                # Continue searching
            }
        }
    }
}

if ($foundPaths.Count -eq 0) {
    Write-Host "`n✗ ERROR: Git Bash not found on your system!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install Git for Windows:" -ForegroundColor Yellow
    Write-Host "  1. Download from: https://git-scm.com/downloads/win" -ForegroundColor Yellow
    Write-Host "  2. Run the installer" -ForegroundColor Yellow
    Write-Host "  3. Ensure 'Git Bash Here' option is selected during installation" -ForegroundColor Yellow
    Write-Host "  4. Complete the installation" -ForegroundColor Yellow
    Write-Host "  5. Run this script again" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# Step 2: Select bash.exe to use
$selectedPath = $null

if ($foundPaths.Count -eq 1) {
    $selectedPath = $foundPaths[0]
    Write-Host "`n[2] Using Git Bash at: $selectedPath" -ForegroundColor Yellow
} else {
    Write-Host "`n[2] Multiple Git Bash installations found:" -ForegroundColor Yellow
    Write-Host ""
    
    for ($i = 0; $i -lt $foundPaths.Count; $i++) {
        Write-Host "  $($i + 1). $($foundPaths[$i])" -ForegroundColor Cyan
    }
    
    Write-Host ""
    Write-Host "Enter the number of the installation to use (default: 1): " -NoNewline -ForegroundColor Yellow
    $selection = Read-Host
    
    if ([string]::IsNullOrWhiteSpace($selection)) {
        $selection = "1"
    }
    
    $index = [int]$selection - 1
    if ($index -ge 0 -and $index -lt $foundPaths.Count) {
        $selectedPath = $foundPaths[$index]
        Write-Host "  Selected: $selectedPath" -ForegroundColor Green
    } else {
        Write-Host "  Invalid selection. Using first option: $($foundPaths[0])" -ForegroundColor Yellow
        $selectedPath = $foundPaths[0]
    }
}

# Step 3: Verify bash.exe works
Write-Host "`n[3] Testing bash.exe..." -ForegroundColor Yellow

try {
    $bashVersion = & $selectedPath --version 2>&1 | Select-Object -First 1
    Write-Host "  ✓ Bash version: $bashVersion" -ForegroundColor Green
    
    $testOutput = & $selectedPath -c "echo 'test'" 2>&1
    if ($testOutput -eq "test") {
        Write-Host "  ✓ Bash commands working correctly" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ Bash test command produced unexpected output" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ✗ ERROR: Failed to execute bash.exe" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "The bash.exe file may be corrupted. Try reinstalling Git for Windows." -ForegroundColor Yellow
    exit 1
}

# Step 4: Check existing environment variable
Write-Host "`n[4] Checking existing configuration..." -ForegroundColor Yellow

$existingValue = [System.Environment]::GetEnvironmentVariable("CLAUDE_CODE_GIT_BASH_PATH", [System.EnvironmentVariableTarget]::User)
$existingSystemValue = [System.Environment]::GetEnvironmentVariable("CLAUDE_CODE_GIT_BASH_PATH", [System.EnvironmentVariableTarget]::Machine)

if ($existingValue) {
    Write-Host "  Existing user-level variable: $existingValue" -ForegroundColor Gray
    
    if ($existingValue -eq $selectedPath) {
        Write-Host "  ✓ Already configured correctly!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Environment variable is already set to the correct path." -ForegroundColor Green
        Write-Host "If Claude Code is not working, try:" -ForegroundColor Yellow
        Write-Host "  • Restarting your terminal/IDE" -ForegroundColor Yellow
        Write-Host "  • Restarting Windows" -ForegroundColor Yellow
        Write-Host "  • Running the validation script: .\validate-setup.ps1" -ForegroundColor Yellow
        Write-Host ""
        exit 0
    } else {
        Write-Host "  ⚠ Variable is set to a different path" -ForegroundColor Yellow
    }
}

if ($existingSystemValue) {
    Write-Host "  Existing system-level variable: $existingSystemValue" -ForegroundColor Gray
}

# Step 5: Set environment variable
Write-Host "`n[5] Setting environment variable..." -ForegroundColor Yellow

$target = [System.EnvironmentVariableTarget]::User
$targetName = "user"

if ($isAdmin) {
    Write-Host "  Configure for:" -ForegroundColor Gray
    Write-Host "    1. Current user only (recommended)" -ForegroundColor Gray
    Write-Host "    2. All users (system-wide)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Enter choice (default: 1): " -NoNewline -ForegroundColor Yellow
    $choice = Read-Host
    
    if ($choice -eq "2") {
        $target = [System.EnvironmentVariableTarget]::Machine
        $targetName = "system"
    }
}

Write-Host "  Setting $targetName-level environment variable..." -ForegroundColor Gray

try {
    [System.Environment]::SetEnvironmentVariable(
        "CLAUDE_CODE_GIT_BASH_PATH",
        $selectedPath,
        $target
    )
    
    # Also set for current session
    $env:CLAUDE_CODE_GIT_BASH_PATH = $selectedPath
    
    Write-Host "  ✓ Environment variable set successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Variable: CLAUDE_CODE_GIT_BASH_PATH" -ForegroundColor Cyan
    Write-Host "  Value: $selectedPath" -ForegroundColor Cyan
    Write-Host "  Scope: $targetName" -ForegroundColor Cyan
    
} catch {
    Write-Host "  ✗ ERROR: Failed to set environment variable" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Try running PowerShell as Administrator and run this script again." -ForegroundColor Yellow
    exit 1
}

# Step 6: Final verification
Write-Host "`n[6] Verifying configuration..." -ForegroundColor Yellow

$verifyValue = $env:CLAUDE_CODE_GIT_BASH_PATH

if ($verifyValue -eq $selectedPath) {
    Write-Host "  ✓ Configuration verified!" -ForegroundColor Green
} else {
    Write-Host "  ⚠ Warning: Current session may not reflect changes" -ForegroundColor Yellow
    Write-Host "  You may need to restart your terminal" -ForegroundColor Yellow
}

# Success message
Write-Host "`n=================================" -ForegroundColor Green
Write-Host "✓ Setup Complete!" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green
Write-Host ""

Write-Host "Git Bash has been configured for Claude Code!" -ForegroundColor Green
Write-Host ""

Write-Host "IMPORTANT NEXT STEPS:" -ForegroundColor Yellow
Write-Host "  1. Close and reopen your terminal/command prompt" -ForegroundColor Yellow
Write-Host "  2. If using an IDE (VS Code, etc.), restart it completely" -ForegroundColor Yellow
Write-Host "  3. If issues persist, restart Windows" -ForegroundColor Yellow
Write-Host ""

Write-Host "To verify your setup is working correctly:" -ForegroundColor Cyan
Write-Host "  Run: .\validate-setup.ps1" -ForegroundColor Cyan
Write-Host ""

Write-Host "For troubleshooting and more information:" -ForegroundColor Cyan
Write-Host "  See: WINDOWS_SETUP.md" -ForegroundColor Cyan
Write-Host ""

Write-Host "You're now ready to use Claude Code on Windows! 🎉" -ForegroundColor Green
Write-Host ""

exit 0
