# Claude Code Git Bash Validation Script for Windows
# This script validates that Git Bash is properly configured for Claude Code

Write-Host "`n=================================" -ForegroundColor Cyan
Write-Host "Claude Code Git Bash Validator" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

$script:issuesFound = @()
$script:warnings = @()
$script:passedChecks = 0
$script:totalChecks = 0

function Test-Check {
    param(
        [string]$Name,
        [scriptblock]$Test,
        [string]$SuccessMessage,
        [string]$FailureMessage,
        [string]$FixInstructions,
        [switch]$IsWarning
    )
    
    $script:totalChecks++
    Write-Host "Checking: $Name..." -NoNewline
    
    try {
        $result = & $Test
        if ($result) {
            Write-Host " ✓ PASS" -ForegroundColor Green
            if ($SuccessMessage) {
                Write-Host "  → $SuccessMessage" -ForegroundColor Gray
            }
            $script:passedChecks++
            return $true
        } else {
            if ($IsWarning) {
                Write-Host " ⚠ WARNING" -ForegroundColor Yellow
                $script:warnings += @{
                    Name = $Name
                    Message = $FailureMessage
                    Fix = $FixInstructions
                }
            } else {
                Write-Host " ✗ FAIL" -ForegroundColor Red
                $script:issuesFound += @{
                    Name = $Name
                    Message = $FailureMessage
                    Fix = $FixInstructions
                }
            }
            if ($FailureMessage) {
                Write-Host "  → $FailureMessage" -ForegroundColor Gray
            }
            return $false
        }
    } catch {
        Write-Host " ✗ ERROR" -ForegroundColor Red
        Write-Host "  → $($_.Exception.Message)" -ForegroundColor Gray
        $script:issuesFound += @{
            Name = $Name
            Message = "Error during check: $($_.Exception.Message)"
            Fix = $FixInstructions
        }
        return $false
    }
}

# Check 1: Git for Windows Installation
Write-Host "`n[1] Git for Windows Installation" -ForegroundColor Yellow
Write-Host "================================" -ForegroundColor Yellow

Test-Check -Name "Git executable exists" -Test {
    $null -ne (Get-Command git -ErrorAction SilentlyContinue)
} -SuccessMessage "Git is installed and in PATH" `
  -FailureMessage "Git not found in PATH" `
  -FixInstructions "Install Git for Windows from https://git-scm.com/downloads/win" `
  -IsWarning

$gitVersion = $null
try {
    $gitVersion = git --version 2>$null
    if ($gitVersion) {
        Write-Host "  Git Version: $gitVersion" -ForegroundColor Gray
    }
} catch {
    # Git not available, already reported above
}

# Check 2: bash.exe Location
Write-Host "`n[2] bash.exe Location" -ForegroundColor Yellow
Write-Host "=====================" -ForegroundColor Yellow

$commonPaths = @(
    "C:\Program Files\Git\bin\bash.exe",
    "C:\Program Files (x86)\Git\bin\bash.exe",
    "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe",
    "$env:ProgramFiles\Git\bin\bash.exe"
)

$foundPaths = @()
foreach ($path in $commonPaths) {
    if (Test-Path $path) {
        $foundPaths += $path
        Write-Host "  Found: $path" -ForegroundColor Green
    }
}

Test-Check -Name "bash.exe exists in common locations" -Test {
    $foundPaths.Count -gt 0
} -SuccessMessage "$($foundPaths.Count) bash.exe location(s) found" `
  -FailureMessage "bash.exe not found in any common location" `
  -FixInstructions "Install Git for Windows with Git Bash option enabled"

if ($foundPaths.Count -gt 1) {
    Write-Host "  ⚠ Multiple bash.exe installations found" -ForegroundColor Yellow
    Write-Host "  Ensure CLAUDE_CODE_GIT_BASH_PATH points to the correct one" -ForegroundColor Yellow
}

# Check 3: Environment Variable
Write-Host "`n[3] Environment Variable Configuration" -ForegroundColor Yellow
Write-Host "======================================" -ForegroundColor Yellow

$envVarValue = [System.Environment]::GetEnvironmentVariable("CLAUDE_CODE_GIT_BASH_PATH", [System.EnvironmentVariableTarget]::User)
$envVarValueSystem = [System.Environment]::GetEnvironmentVariable("CLAUDE_CODE_GIT_BASH_PATH", [System.EnvironmentVariableTarget]::Machine)
$envVarValueCurrent = $env:CLAUDE_CODE_GIT_BASH_PATH

Test-Check -Name "CLAUDE_CODE_GIT_BASH_PATH environment variable is set" -Test {
    -not [string]::IsNullOrWhiteSpace($envVarValueCurrent)
} -SuccessMessage "Environment variable is set" `
  -FailureMessage "Environment variable is not set" `
  -FixInstructions "Set CLAUDE_CODE_GIT_BASH_PATH using: [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', [System.EnvironmentVariableTarget]::User)"

if ($envVarValueCurrent) {
    Write-Host "  Current Value: $envVarValueCurrent" -ForegroundColor Gray
    
    if ($envVarValue) {
        Write-Host "  User Level: $envVarValue" -ForegroundColor Gray
    }
    if ($envVarValueSystem) {
        Write-Host "  System Level: $envVarValueSystem" -ForegroundColor Gray
    }
}

# Check 4: Path Validity
Write-Host "`n[4] Path Validation" -ForegroundColor Yellow
Write-Host "====================" -ForegroundColor Yellow

if ($envVarValueCurrent) {
    Test-Check -Name "bash.exe exists at specified path" -Test {
        Test-Path $envVarValueCurrent
    } -SuccessMessage "bash.exe found at specified location" `
      -FailureMessage "bash.exe NOT found at: $envVarValueCurrent" `
      -FixInstructions "Update CLAUDE_CODE_GIT_BASH_PATH to point to a valid bash.exe location"
    
    Test-Check -Name "Path points to bash.exe (not just directory)" -Test {
        $envVarValueCurrent -like "*bash.exe"
    } -SuccessMessage "Path correctly points to bash.exe executable" `
      -FailureMessage "Path should end with 'bash.exe'" `
      -FixInstructions "Ensure path includes the filename: e.g., 'C:\Program Files\Git\bin\bash.exe'" `
      -IsWarning
    
    Test-Check -Name "Path does not contain invalid characters" -Test {
        $envVarValueCurrent -notmatch '[<>"|?*]' -and $envVarValueCurrent -notmatch '[\x00-\x1F]'
    } -SuccessMessage "Path format is valid" `
      -FailureMessage "Path contains invalid characters" `
      -FixInstructions "Remove any invalid characters from the path"
}

# Check 5: Bash Execution
Write-Host "`n[5] Bash Execution Test" -ForegroundColor Yellow
Write-Host "========================" -ForegroundColor Yellow

if ($envVarValueCurrent -and (Test-Path $envVarValueCurrent)) {
    Test-Check -Name "bash.exe is executable" -Test {
        try {
            $output = & $envVarValueCurrent --version 2>&1
            $output -like "*bash*"
        } catch {
            $false
        }
    } -SuccessMessage "bash.exe executed successfully" `
      -FailureMessage "Failed to execute bash.exe" `
      -FixInstructions "Check file permissions and ensure it's a valid bash executable"
    
    try {
        $bashVersion = & $envVarValueCurrent --version 2>&1 | Select-Object -First 1
        Write-Host "  Bash Version: $bashVersion" -ForegroundColor Gray
    } catch {
        # Already reported as failed above
    }
    
    Test-Check -Name "bash can execute simple commands" -Test {
        try {
            $output = & $envVarValueCurrent -c "echo 'test'" 2>&1
            $output -eq "test"
        } catch {
            $false
        }
    } -SuccessMessage "Bash commands execute correctly" `
      -FailureMessage "Bash cannot execute commands properly" `
      -FixInstructions "Verify bash.exe is not corrupted, reinstall Git for Windows if needed"
}

# Check 6: Common Issues
Write-Host "`n[6] Common Issue Detection" -ForegroundColor Yellow
Write-Host "===========================" -ForegroundColor Yellow

Test-Check -Name "No conflicting bash in system PATH" -Test {
    $pathBash = Get-Command bash -ErrorAction SilentlyContinue
    if ($pathBash -and $envVarValueCurrent) {
        $pathBash.Source -eq $envVarValueCurrent -or $foundPaths -contains $pathBash.Source
    } else {
        $true  # Not an issue if no bash in PATH
    }
} -SuccessMessage "No PATH conflicts detected" `
  -FailureMessage "Different bash.exe found in PATH" `
  -FixInstructions "Ensure CLAUDE_CODE_GIT_BASH_PATH points to the correct bash installation" `
  -IsWarning

Test-Check -Name "Windows Subsystem for Linux (WSL) bash not conflicting" -Test {
    $wslBash = "C:\Windows\System32\bash.exe"
    if (Test-Path $wslBash) {
        if ($envVarValueCurrent) {
            $envVarValueCurrent -ne $wslBash
        } else {
            $false  # WSL bash exists but no env var set - could be an issue
        }
    } else {
        $true  # WSL not installed, not an issue
    }
} -SuccessMessage "No WSL bash conflict" `
  -FailureMessage "Ensure you're using Git Bash, not WSL bash" `
  -FixInstructions "CLAUDE_CODE_GIT_BASH_PATH should point to Git's bash.exe, not C:\Windows\System32\bash.exe" `
  -IsWarning

# Summary
Write-Host "`n=================================" -ForegroundColor Cyan
Write-Host "Validation Summary" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan

Write-Host "`nResults: $script:passedChecks/$script:totalChecks checks passed" -ForegroundColor $(if ($script:passedChecks -eq $script:totalChecks) { "Green" } else { "Yellow" })

if ($script:issuesFound.Count -eq 0 -and $script:warnings.Count -eq 0) {
    Write-Host "`n✓ SUCCESS: Your Git Bash setup is correctly configured for Claude Code!" -ForegroundColor Green
    Write-Host "`nYou're ready to use Claude Code on Windows!" -ForegroundColor Green
} else {
    if ($script:issuesFound.Count -gt 0) {
        Write-Host "`n✗ ISSUES FOUND ($($script:issuesFound.Count)):" -ForegroundColor Red
        Write-Host "==================" -ForegroundColor Red
        
        $issueNum = 1
        foreach ($issue in $script:issuesFound) {
            Write-Host "`n$issueNum. $($issue.Name)" -ForegroundColor Red
            Write-Host "   Problem: $($issue.Message)" -ForegroundColor Gray
            Write-Host "   Fix: $($issue.Fix)" -ForegroundColor Yellow
            $issueNum++
        }
    }
    
    if ($script:warnings.Count -gt 0) {
        Write-Host "`n⚠ WARNINGS ($($script:warnings.Count)):" -ForegroundColor Yellow
        Write-Host "===========" -ForegroundColor Yellow
        
        $warnNum = 1
        foreach ($warning in $script:warnings) {
            Write-Host "`n$warnNum. $($warning.Name)" -ForegroundColor Yellow
            Write-Host "   Issue: $($warning.Message)" -ForegroundColor Gray
            Write-Host "   Recommendation: $($warning.Fix)" -ForegroundColor Gray
            $warnNum++
        }
    }
}

# Recommendations
Write-Host "`n=================================" -ForegroundColor Cyan
Write-Host "Next Steps" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan

if ($script:issuesFound.Count -gt 0) {
    Write-Host "`n1. Follow the fix instructions above" -ForegroundColor Yellow
    Write-Host "2. Restart your terminal/IDE after making changes" -ForegroundColor Yellow
    Write-Host "3. Run this validation script again" -ForegroundColor Yellow
    Write-Host "4. Refer to WINDOWS_SETUP.md for detailed instructions" -ForegroundColor Yellow
} elseif ($script:warnings.Count -gt 0) {
    Write-Host "`nYour setup should work, but consider addressing the warnings above." -ForegroundColor Yellow
    Write-Host "Refer to WINDOWS_SETUP.md for more information." -ForegroundColor Yellow
} else {
    Write-Host "`nNo action needed - you're all set!" -ForegroundColor Green
    Write-Host "If you still experience issues with Claude Code:" -ForegroundColor Gray
    Write-Host "  • Restart your IDE/editor completely" -ForegroundColor Gray
    Write-Host "  • Check Claude Code documentation" -ForegroundColor Gray
    Write-Host "  • Review WINDOWS_SETUP.md troubleshooting section" -ForegroundColor Gray
}

# Quick Fix Suggestions
if ($script:issuesFound.Count -gt 0 -or $script:warnings.Count -gt 0) {
    Write-Host "`n=================================" -ForegroundColor Cyan
    Write-Host "Quick Fix Commands" -ForegroundColor Cyan
    Write-Host "=================================" -ForegroundColor Cyan
    
    if (-not $envVarValueCurrent) {
        Write-Host "`nTo set environment variable (run as Administrator):" -ForegroundColor Yellow
        
        if ($foundPaths.Count -gt 0) {
            $recommendedPath = $foundPaths[0]
            Write-Host @"

[System.Environment]::SetEnvironmentVariable(
    'CLAUDE_CODE_GIT_BASH_PATH',
    '$recommendedPath',
    [System.EnvironmentVariableTarget]::User
)
"@ -ForegroundColor Cyan
            Write-Host "`nThen restart your terminal/IDE." -ForegroundColor Yellow
        } else {
            Write-Host "`nFirst install Git for Windows, then run this script again." -ForegroundColor Yellow
        }
    }
}

Write-Host "`n=================================" -ForegroundColor Cyan
Write-Host "Validation Complete" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Exit with appropriate code
if ($script:issuesFound.Count -gt 0) {
    exit 1
} else {
    exit 0
}
