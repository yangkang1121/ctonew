# Claude Code Git-Bash Setup Verification Script
# This script verifies that git-bash is properly configured for Claude Code on Windows

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "Claude Code Git-Bash Configuration Validator" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

$script:issuesFound = 0
$script:warningsFound = 0

function Write-Success {
    param([string]$Message)
    Write-Host "✓ " -ForegroundColor Green -NoNewline
    Write-Host $Message
}

function Write-Failure {
    param([string]$Message)
    Write-Host "✗ " -ForegroundColor Red -NoNewline
    Write-Host $Message
    $script:issuesFound++
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠ " -ForegroundColor Yellow -NoNewline
    Write-Host $Message
    $script:warningsFound++
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ " -ForegroundColor Blue -NoNewline
    Write-Host $Message
}

# Test 1: Check if git-bash is in PATH
Write-Host "Test 1: Checking if bash is in system PATH..." -ForegroundColor Yellow
try {
    $bashInPath = Get-Command bash -ErrorAction SilentlyContinue
    if ($bashInPath) {
        Write-Success "Bash found in PATH: $($bashInPath.Source)"
        
        # Test if it's git-bash
        $version = & bash --version 2>&1 | Select-Object -First 1
        if ($version -match "GNU bash") {
            Write-Success "Verified as GNU bash: $version"
        }
    } else {
        Write-Warning "Bash not found in system PATH (this is OK if environment variable is set)"
    }
} catch {
    Write-Warning "Could not check PATH for bash: $($_.Exception.Message)"
}
Write-Host ""

# Test 2: Check for CLAUDE_CODE_GIT_BASH_PATH environment variable
Write-Host "Test 2: Checking CLAUDE_CODE_GIT_BASH_PATH environment variable..." -ForegroundColor Yellow

$userEnvVar = [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User')
$machineEnvVar = [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine')
$processEnvVar = $env:CLAUDE_CODE_GIT_BASH_PATH

if ($processEnvVar) {
    Write-Success "Environment variable is set: $processEnvVar"
    
    if ($userEnvVar) {
        Write-Info "Set at User level: $userEnvVar"
    }
    if ($machineEnvVar) {
        Write-Info "Set at Machine level: $machineEnvVar"
    }
    
    $bashPath = $processEnvVar
} elseif ($userEnvVar) {
    Write-Warning "Variable set at User level but not loaded in current session: $userEnvVar"
    Write-Info "You may need to restart this terminal or application"
    $bashPath = $userEnvVar
} elseif ($machineEnvVar) {
    Write-Warning "Variable set at Machine level but not loaded in current session: $machineEnvVar"
    Write-Info "You may need to restart this terminal or application"
    $bashPath = $machineEnvVar
} else {
    Write-Failure "CLAUDE_CODE_GIT_BASH_PATH environment variable is not set"
    $bashPath = $null
}
Write-Host ""

# Test 3: Search for git-bash installation
Write-Host "Test 3: Searching for git-bash installations..." -ForegroundColor Yellow

$commonPaths = @(
    "C:\Program Files\Git\bin\bash.exe",
    "C:\Program Files (x86)\Git\bin\bash.exe",
    "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe",
    "$env:USERPROFILE\scoop\apps\git\current\bin\bash.exe",
    "C:\tools\git\bin\bash.exe"
)

$foundInstallations = @()
foreach ($path in $commonPaths) {
    if (Test-Path $path) {
        $foundInstallations += $path
        Write-Success "Found git-bash at: $path"
    }
}

if ($foundInstallations.Count -eq 0) {
    Write-Warning "No git-bash installations found in common locations"
    Write-Info "Attempting broader search (this may take a moment)..."
    
    $searchRoots = @("C:\Program Files", "C:\Program Files (x86)", $env:LOCALAPPDATA)
    foreach ($root in $searchRoots) {
        if (Test-Path $root) {
            try {
                $found = Get-ChildItem -Path $root -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue |
                         Where-Object { $_.Directory.Name -eq "bin" -and $_.Directory.Parent.Name -match "git" } |
                         Select-Object -First 3
                
                foreach ($file in $found) {
                    $foundInstallations += $file.FullName
                    Write-Success "Found git-bash at: $($file.FullName)"
                }
            } catch {
                # Silently continue if search fails
            }
        }
    }
}

if ($foundInstallations.Count -gt 1) {
    Write-Warning "Multiple git-bash installations found. Make sure CLAUDE_CODE_GIT_BASH_PATH points to the correct one."
}
Write-Host ""

# Test 4: Verify bash executable works
Write-Host "Test 4: Testing bash executable..." -ForegroundColor Yellow

$testPath = $null
if ($bashPath -and (Test-Path $bashPath)) {
    $testPath = $bashPath
    Write-Info "Testing configured bash path: $bashPath"
} elseif ($foundInstallations.Count -gt 0) {
    $testPath = $foundInstallations[0]
    Write-Info "Testing discovered bash path: $testPath"
} elseif ($bashInPath) {
    $testPath = $bashInPath.Source
    Write-Info "Testing bash from PATH: $testPath"
}

if ($testPath) {
    try {
        # Test if file exists
        if (Test-Path $testPath) {
            Write-Success "Bash executable exists at: $testPath"
            
            # Test if it can be executed
            $output = & $testPath --version 2>&1 | Select-Object -First 1
            if ($LASTEXITCODE -eq 0) {
                Write-Success "Bash executes successfully"
                Write-Info "Version: $output"
            } else {
                Write-Failure "Bash exists but failed to execute"
                Write-Info "Error: $output"
            }
        } else {
            Write-Failure "Configured bash path does not exist: $testPath"
        }
    } catch {
        Write-Failure "Failed to execute bash: $($_.Exception.Message)"
    }
} else {
    Write-Failure "No bash executable found to test"
}
Write-Host ""

# Test 5: Check for WSL bash (common mistake)
Write-Host "Test 5: Checking for WSL bash (potential conflict)..." -ForegroundColor Yellow
try {
    $wslPath = "C:\Windows\System32\bash.exe"
    if (Test-Path $wslPath) {
        Write-Warning "WSL bash found at $wslPath"
        Write-Info "Make sure Claude Code uses git-bash, not WSL bash"
        
        if ($bashPath -eq $wslPath) {
            Write-Failure "CLAUDE_CODE_GIT_BASH_PATH is pointing to WSL bash instead of git-bash!"
            Write-Info "You need to change it to point to git-bash from Git for Windows"
        }
    } else {
        Write-Success "No WSL bash conflict detected"
    }
} catch {
    Write-Info "Could not check for WSL bash"
}
Write-Host ""

# Summary and Recommendations
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

if ($script:issuesFound -eq 0 -and $script:warningsFound -eq 0) {
    Write-Host ""
    Write-Success "All checks passed! Your git-bash setup appears to be correct."
    Write-Host ""
    Write-Host "You should be able to use Claude Code without issues." -ForegroundColor Green
    Write-Host ""
} elseif ($script:issuesFound -eq 0) {
    Write-Host ""
    Write-Warning "Setup is functional but has $script:warningsFound warning(s)."
    Write-Host ""
    Write-Host "Claude Code should work, but review the warnings above." -ForegroundColor Yellow
    Write-Host ""
} else {
    Write-Host ""
    Write-Failure "Found $script:issuesFound critical issue(s) and $script:warningsFound warning(s)."
    Write-Host ""
    Write-Host "Recommendations:" -ForegroundColor Red
    Write-Host ""
    
    if (-not $processEnvVar -and $foundInstallations.Count -gt 0) {
        Write-Host "1. Set the CLAUDE_CODE_GIT_BASH_PATH environment variable:" -ForegroundColor Yellow
        Write-Host "   Run this command in PowerShell:" -ForegroundColor White
        Write-Host ""
        Write-Host "   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', '$($foundInstallations[0])', 'User')" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "2. Then restart your terminal/application" -ForegroundColor Yellow
        Write-Host ""
    } elseif ($foundInstallations.Count -eq 0) {
        Write-Host "1. Install Git for Windows from: https://git-scm.com/downloads/win" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "2. After installation, run this script again" -ForegroundColor Yellow
        Write-Host ""
    } elseif ($bashPath -and -not (Test-Path $bashPath)) {
        Write-Host "1. Your CLAUDE_CODE_GIT_BASH_PATH points to a non-existent location" -ForegroundColor Yellow
        Write-Host "   Current value: $bashPath" -ForegroundColor White
        Write-Host ""
        if ($foundInstallations.Count -gt 0) {
            Write-Host "2. Update it to point to an existing installation:" -ForegroundColor Yellow
            Write-Host "   Run this command in PowerShell:" -ForegroundColor White
            Write-Host ""
            Write-Host "   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', '$($foundInstallations[0])', 'User')" -ForegroundColor Cyan
            Write-Host ""
        }
    }
    
    Write-Host "For more help, see the troubleshooting guide:" -ForegroundColor Yellow
    Write-Host "docs/TROUBLESHOOTING.md" -ForegroundColor Cyan
    Write-Host ""
}

# Additional helpful information
if ($foundInstallations.Count -gt 0 -and -not $processEnvVar) {
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host "Quick Fix" -ForegroundColor Cyan
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Copy and run one of these commands to set up the environment variable:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "For current user only:" -ForegroundColor White
    Write-Host "[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', '$($foundInstallations[0])', 'User')" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "For all users (requires Administrator PowerShell):" -ForegroundColor White
    Write-Host "[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', '$($foundInstallations[0])', 'Machine')" -ForegroundColor Cyan
    Write-Host ""
}

Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Exit with appropriate code
if ($script:issuesFound -gt 0) {
    exit 1
} else {
    exit 0
}
