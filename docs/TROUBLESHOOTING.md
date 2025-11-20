# Claude Code Git-Bash Troubleshooting Guide

This comprehensive troubleshooting guide addresses common issues when configuring Claude Code with git-bash on Windows.

## Table of Contents

1. [Installation Issues](#installation-issues)
2. [Environment Variable Issues](#environment-variable-issues)
3. [Path and Permission Issues](#path-and-permission-issues)
4. [Execution Issues](#execution-issues)
5. [WSL Conflicts](#wsl-conflicts)
6. [Advanced Troubleshooting](#advanced-troubleshooting)
7. [Best Practices](#best-practices)

---

## Installation Issues

### Git-Bash Not Installed

**Symptom:** Validation script reports no git-bash installation found.

**Solution:**
1. Download Git for Windows: [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win)
2. Run the installer
3. **Important installation options:**
   - Choose "Git from the command line and also from 3rd-party software"
   - Select "Use the native Windows Secure Channel library" (recommended)
   - Choose "Checkout Windows-style, commit Unix-style line endings"
   - Select "Use Windows' default console window" or "Use MinTTY"
4. After installation, verify by opening a new Command Prompt and running:
   ```cmd
   bash --version
   ```

### Multiple Git Installations

**Symptom:** Multiple git-bash installations found, unsure which to use.

**Solution:**
1. List all installations:
   ```powershell
   Get-ChildItem -Path "C:\" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | 
   Where-Object {$_.Directory.Name -eq "bin"} | 
   Select-Object FullName, Directory, CreationTime
   ```

2. Choose based on:
   - **Most recent installation date** - Usually the best choice
   - **Highest version number** - Check with `bash --version`
   - **System-wide vs user installation** - System-wide is in `Program Files`

3. Set `CLAUDE_CODE_GIT_BASH_PATH` to your preferred installation

### Portable Git Installation

**Symptom:** Using portable Git, non-standard installation path.

**Solution:**
1. Locate your portable Git folder (e.g., `D:\PortableApps\Git`)
2. Find `bash.exe` inside the `bin` subfolder
3. Set the full path:
   ```powershell
   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'D:\PortableApps\Git\bin\bash.exe', 'User')
   ```

### Package Manager Installations

**Symptom:** Installed Git via Scoop, Chocolatey, or other package managers.

**Solutions:**

**Scoop:**
```powershell
# Typical location
$bashPath = "$env:USERPROFILE\scoop\apps\git\current\bin\bash.exe"
if (Test-Path $bashPath) {
    [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $bashPath, 'User')
}
```

**Chocolatey:**
```powershell
# Usually installs to standard location
$bashPath = "C:\Program Files\Git\bin\bash.exe"
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $bashPath, 'User')
```

**Winget:**
```powershell
# Check installation location
winget list --name "Git for Windows"
# Then set path accordingly
```

---

## Environment Variable Issues

### Environment Variable Not Recognized

**Symptom:** Set the variable but Claude Code still doesn't recognize it.

**Solutions:**

1. **Verify the variable is actually set:**
   ```powershell
   # Check all scopes
   [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User')
   [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine')
   $env:CLAUDE_CODE_GIT_BASH_PATH
   ```

2. **Restart everything:**
   - Close all PowerShell/CMD windows
   - Close Claude Code completely
   - Check Task Manager for lingering Claude Code processes
   - Reopen Claude Code

3. **Try logging out and back in:**
   - Some applications only load environment variables at login

4. **Check variable spelling:**
   - Must be exactly: `CLAUDE_CODE_GIT_BASH_PATH`
   - Case-insensitive on Windows, but use correct case for consistency

### Variable Set But Not Loading in New Sessions

**Symptom:** Variable shows in one session but not others.

**Solution:**
1. Check which scope was used:
   ```powershell
   # See where it's set
   Get-Item Env:CLAUDE_CODE_GIT_BASH_PATH -ErrorAction SilentlyContinue
   ```

2. Set at appropriate scope:
   ```powershell
   # User scope (persists for your user)
   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
   
   # Machine scope (persists system-wide, requires admin)
   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'Machine')
   ```

3. Refresh environment variables in current session:
   ```powershell
   $env:CLAUDE_CODE_GIT_BASH_PATH = [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User')
   ```

### Process-Level vs Persistent Variables

**Symptom:** Variable works in current session but disappears after restart.

**Issue:** Using `$env:` or `set` creates temporary variables.

**Don't do this:**
```powershell
# This only affects current session
$env:CLAUDE_CODE_GIT_BASH_PATH = "C:\Program Files\Git\bin\bash.exe"
```

```cmd
REM This only affects current session
set CLAUDE_CODE_GIT_BASH_PATH=C:\Program Files\Git\bin\bash.exe
```

**Do this instead:**
```powershell
# This persists across sessions
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
```

```cmd
REM This persists across sessions
setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
```

---

## Path and Permission Issues

### Access Denied Error

**Symptom:** "Access Denied" when setting system-level variables.

**Solutions:**

1. **Option A - Run as Administrator:**
   - Right-click PowerShell → "Run as Administrator"
   - Or right-click Command Prompt → "Run as Administrator"
   - Then set the variable at Machine scope

2. **Option B - Use User scope instead:**
   ```powershell
   # No admin required
   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
   ```

### Spaces in Path Causing Issues

**Symptom:** Path with spaces (like `Program Files`) not working correctly.

**Solution:**

1. **Always use quotes with setx:**
   ```cmd
   setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
   ```

2. **PowerShell handles this automatically:**
   ```powershell
   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
   ```

3. **Verify the path stored correctly:**
   ```powershell
   $env:CLAUDE_CODE_GIT_BASH_PATH
   # Should output: C:\Program Files\Git\bin\bash.exe
   ```

### Path Doesn't Exist Error

**Symptom:** bash.exe not found at specified location.

**Solutions:**

1. **Verify the file actually exists:**
   ```powershell
   Test-Path "C:\Program Files\Git\bin\bash.exe"
   ```

2. **Search for the correct location:**
   ```powershell
   Get-ChildItem -Path "C:\Program Files" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue
   ```

3. **Check for typos:**
   - Common mistake: `bash.exe` vs `bash`
   - Must include `.exe` extension
   - Check for extra spaces: `bash .exe` vs `bash.exe`

4. **Reinstall Git if necessary:**
   - Git might have been partially installed or corrupted

### UNC Path Issues

**Symptom:** Installing Git on a network drive or UNC path.

**Solution:**
- Claude Code may have issues with UNC paths
- **Recommended:** Install Git for Windows locally on C: drive
- If you must use a network location, map it to a drive letter first:
  ```cmd
  net use Z: \\server\share
  ```

---

## Execution Issues

### Bash Executes But Produces Errors

**Symptom:** bash.exe exists but fails to run properly.

**Solutions:**

1. **Test bash directly:**
   ```cmd
   "C:\Program Files\Git\bin\bash.exe" --version
   ```

2. **Check for corruption:**
   - Reinstall Git for Windows
   - Run installer in repair mode if available

3. **Check antivirus/security software:**
   - Some security software blocks bash execution
   - Add bash.exe to whitelist/exclusions

4. **Verify dependencies:**
   ```cmd
   "C:\Program Files\Git\bin\bash.exe" -c "echo test"
   ```

### Bash Runs But Claude Code Still Fails

**Symptom:** Bash works in terminal but Claude Code doesn't work.

**Solutions:**

1. **Completely restart Claude Code:**
   - Close all Claude Code windows
   - Open Task Manager (Ctrl+Shift+Esc)
   - End any Claude Code processes
   - Restart Claude Code

2. **Verify Claude Code can see the variable:**
   - Create a test to verify environment is loaded
   - Check Claude Code logs/debug output

3. **Check for Claude Code updates:**
   - Ensure you're running the latest version
   - Update if necessary

4. **Clear Claude Code cache/settings:**
   - May need to clear configuration and restart

### Permission Denied When Executing Bash

**Symptom:** "Permission denied" or "Access is denied" errors.

**Solutions:**

1. **Check file permissions:**
   - Right-click bash.exe → Properties → Security
   - Ensure your user has Read & Execute permissions

2. **Run Claude Code as Administrator (temporary test):**
   - If this fixes it, it's a permission issue
   - Fix permissions rather than always running as admin

3. **Check if directory is restricted:**
   - Some corporate environments restrict Program Files execution

4. **Antivirus blocking:**
   - Check antivirus logs
   - Add bash.exe to exclusions

---

## WSL Conflicts

### Accidentally Using WSL Bash Instead of Git-Bash

**Symptom:** Claude Code tries to use WSL bash instead of git-bash.

**Issue:** Windows has two different bash implementations:
- **Git-Bash:** From Git for Windows (needed for Claude Code)
- **WSL Bash:** From Windows Subsystem for Linux (not compatible)

**Solution:**

1. **Verify which bash is in PATH:**
   ```cmd
   where bash
   ```

2. **If C:\Windows\System32\bash.exe is listed first:**
   - This is WSL bash
   - You need to explicitly set CLAUDE_CODE_GIT_BASH_PATH

3. **Set environment variable to git-bash:**
   ```powershell
   [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
   ```

4. **Verify it's not pointing to WSL:**
   ```powershell
   if ($env:CLAUDE_CODE_GIT_BASH_PATH -eq "C:\Windows\System32\bash.exe") {
       Write-Host "ERROR: Pointing to WSL bash!" -ForegroundColor Red
   }
   ```

### WSL Bash Errors in Claude Code

**Symptom:** Getting Linux-style errors or incompatibility issues.

**Solution:**
- Claude Code requires Git-Bash specifically
- WSL bash won't work even if Linux environment is configured
- Must use Git for Windows bash.exe

---

## Advanced Troubleshooting

### Debug: Finding All Bash Installations

**Comprehensive search script:**
```powershell
Write-Host "Searching for all bash.exe installations..." -ForegroundColor Yellow

$drives = Get-PSDrive -PSProvider FileSystem | Where-Object {$_.Free -ne $null}

foreach ($drive in $drives) {
    Write-Host "Searching $($drive.Name):\" -ForegroundColor Cyan
    Get-ChildItem -Path "$($drive.Name):\" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | 
    ForEach-Object {
        Write-Host "Found: $($_.FullName)" -ForegroundColor Green
        & $_.FullName --version 2>&1 | Select-Object -First 1 | ForEach-Object {
            Write-Host "  Version: $_" -ForegroundColor Gray
        }
    }
}
```

### Check Environment Variable History

**See what a variable is set to in all contexts:**
```powershell
$envVar = 'CLAUDE_CODE_GIT_BASH_PATH'

Write-Host "Process scope: " -NoNewline
Write-Host "$($env:CLAUDE_CODE_GIT_BASH_PATH)" -ForegroundColor Cyan

Write-Host "User scope: " -NoNewline
Write-Host "$([System.Environment]::GetEnvironmentVariable($envVar, 'User'))" -ForegroundColor Cyan

Write-Host "Machine scope: " -NoNewline
Write-Host "$([System.Environment]::GetEnvironmentVariable($envVar, 'Machine'))" -ForegroundColor Cyan
```

### Registry Check

**Manually verify registry entries:**
```powershell
# User variables
Get-ItemProperty -Path 'HKCU:\Environment' -Name 'CLAUDE_CODE_GIT_BASH_PATH' -ErrorAction SilentlyContinue

# System variables
Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' -Name 'CLAUDE_CODE_GIT_BASH_PATH' -ErrorAction SilentlyContinue
```

### Create Test Script

**Test bash functionality:**
```powershell
# test-bash.ps1
$bashPath = $env:CLAUDE_CODE_GIT_BASH_PATH
if (-not $bashPath) {
    $bashPath = "C:\Program Files\Git\bin\bash.exe"
}

Write-Host "Testing bash at: $bashPath"

if (Test-Path $bashPath) {
    Write-Host "File exists: YES" -ForegroundColor Green
    
    # Test version
    $version = & $bashPath --version 2>&1 | Select-Object -First 1
    Write-Host "Version: $version"
    
    # Test simple command
    $result = & $bashPath -c "echo 'Hello from bash'"
    Write-Host "Test output: $result"
    
    # Test PATH inside bash
    $bashPath = & $bashPath -c 'echo $PATH'
    Write-Host "Bash PATH: $bashPath"
} else {
    Write-Host "File exists: NO" -ForegroundColor Red
}
```

### Logging and Diagnostics

**Capture detailed diagnostic info:**
```powershell
# diagnose.ps1
$output = @"
=== Claude Code Git-Bash Diagnostic Report ===
Generated: $(Get-Date)

ENVIRONMENT VARIABLE STATUS:
----------------------------
CLAUDE_CODE_GIT_BASH_PATH (Process): $env:CLAUDE_CODE_GIT_BASH_PATH
CLAUDE_CODE_GIT_BASH_PATH (User): $([System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User'))
CLAUDE_CODE_GIT_BASH_PATH (Machine): $([System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine'))

SYSTEM PATH:
------------
$($env:PATH -split ';' | Where-Object {$_ -match 'git|bash'} | ForEach-Object {"  $_"})

BASH IN PATH:
-------------
$(try { (Get-Command bash -ErrorAction Stop).Source } catch { "Not found" })

COMMON LOCATIONS:
-----------------
"@

$locations = @(
    "C:\Program Files\Git\bin\bash.exe",
    "C:\Program Files (x86)\Git\bin\bash.exe",
    "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe",
    "C:\Windows\System32\bash.exe"
)

foreach ($loc in $locations) {
    $exists = Test-Path $loc
    $output += "`n  $loc : $exists"
}

$output | Out-File -FilePath "claude-code-diagnostic.txt" -Encoding UTF8
Write-Host "Diagnostic report saved to: claude-code-diagnostic.txt"
```

---

## Best Practices

### Recommended Configuration

1. **Use User-level variables:**
   - Doesn't require admin rights
   - Easier to update/change
   - Won't affect other users

2. **Standard installation:**
   - Install Git for Windows to default location
   - Use 64-bit version on 64-bit Windows
   - Let installer add to PATH (optional but helpful)

3. **Single installation:**
   - Avoid multiple Git installations if possible
   - Reduces confusion and conflicts

### Verification Checklist

After setting up, verify:

- [ ] Git for Windows is installed
- [ ] bash.exe exists at the specified location
- [ ] `CLAUDE_CODE_GIT_BASH_PATH` is set correctly
- [ ] Environment variable persists after restart
- [ ] Bash executes successfully: `bash --version`
- [ ] Not pointing to WSL bash
- [ ] Claude Code starts without errors
- [ ] Run validation script successfully

### Maintenance

**Regular checks:**
1. After Windows updates
2. After Git for Windows updates
3. When Claude Code behavior changes unexpectedly

**Keep updated:**
- Update Git for Windows periodically
- Check for Claude Code updates
- Verify configuration after major OS updates

---

## Getting More Help

If issues persist after following this guide:

1. **Run the validation script:**
   ```powershell
   .\verify-setup.ps1
   ```

2. **Gather diagnostic information:**
   - Output from validation script
   - Windows version: `winver`
   - Git version: `git --version`
   - Bash version: `bash --version`

3. **Check logs:**
   - Claude Code logs
   - Windows Event Viewer for application errors

4. **Create diagnostic report:**
   - Run the diagnostic script above
   - Include output in support requests

5. **Common search terms:**
   - "Claude Code Windows git-bash"
   - "CLAUDE_CODE_GIT_BASH_PATH not working"
   - "Git for Windows bash.exe location"

---

## Quick Reference Commands

**Check if bash is in PATH:**
```cmd
where bash
```

**Find bash.exe:**
```powershell
Get-ChildItem -Path "C:\Program Files" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue
```

**Set environment variable (User):**
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
```

**Check environment variable:**
```powershell
$env:CLAUDE_CODE_GIT_BASH_PATH
```

**Test bash:**
```cmd
"C:\Program Files\Git\bin\bash.exe" --version
```

**Remove environment variable:**
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $null, 'User')
```

---

**Last Updated:** 2024  
**Version:** 1.0.0
