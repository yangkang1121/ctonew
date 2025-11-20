# Claude Code Windows Setup Guide

This guide will help you configure Claude Code to work with Git Bash on Windows.

## Prerequisites

Claude Code on Windows requires Git Bash to function properly. Git Bash is included with Git for Windows.

## Table of Contents

1. [Verify Git Bash Installation](#verify-git-bash-installation)
2. [Find bash.exe Location](#find-bashexe-location)
3. [Set Environment Variable](#set-environment-variable)
4. [Verify Configuration](#verify-configuration)
5. [Troubleshooting](#troubleshooting)

## Verify Git Bash Installation

### Check if Git Bash is Installed

**Option 1: Using PowerShell**
```powershell
Get-Command bash -ErrorAction SilentlyContinue
```

If Git Bash is in your PATH, you'll see output like:
```
CommandType     Name        Version    Source
-----------     ----        -------    ------
Application     bash.exe    0.0.0.0    C:\Program Files\Git\bin\bash.exe
```

**Option 2: Using Command Prompt**
```cmd
where bash
```

**Option 3: Manual Check**
Check if Git Bash exists in common installation locations:
- `C:\Program Files\Git\bin\bash.exe`
- `C:\Program Files (x86)\Git\bin\bash.exe`
- `C:\Users\<YourUsername>\AppData\Local\Programs\Git\bin\bash.exe`

### Install Git for Windows (if needed)

If Git Bash is not installed:

1. Download Git for Windows from: https://git-scm.com/downloads/win
2. Run the installer
3. During installation, ensure "Git Bash Here" option is selected
4. Complete the installation with default settings
5. Restart your computer (recommended)

## Find bash.exe Location

### Method 1: Search Using PowerShell

Run this PowerShell command to find bash.exe:

```powershell
Get-ChildItem -Path "C:\Program Files" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
```

Or search in all common locations:

```powershell
$searchPaths = @(
    "C:\Program Files\Git\bin\bash.exe",
    "C:\Program Files (x86)\Git\bin\bash.exe",
    "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe",
    "$env:ProgramFiles\Git\bin\bash.exe",
    "$env:ProgramFiles(x86)\Git\bin\bash.exe"
)

foreach ($path in $searchPaths) {
    if (Test-Path $path) {
        Write-Host "Found bash.exe at: $path" -ForegroundColor Green
        break
    }
}
```

### Method 2: Use Windows Search

1. Press `Win + S` to open Windows Search
2. Type `bash.exe`
3. Right-click on "bash.exe" in the results
4. Select "Open file location"
5. In the Explorer window, click on the address bar and copy the full path
6. Add `\bash.exe` to the end of the path

### Method 3: Check Start Menu

1. Open the Start Menu
2. Find "Git Bash" in your applications
3. Right-click on "Git Bash"
4. Select "Open file location"
5. Right-click on the "Git Bash" shortcut
6. Select "Properties"
7. Look at the "Target" field - it will show the path to bash.exe

## Set Environment Variable

You need to set the `CLAUDE_CODE_GIT_BASH_PATH` environment variable to point to your bash.exe location.

### Method 1: Using System Properties (Recommended for Permanent Setup)

1. **Open System Properties:**
   - Press `Win + R` to open Run dialog
   - Type `sysdm.cpl` and press Enter
   - Or: Right-click "This PC" → Properties → Advanced system settings

2. **Access Environment Variables:**
   - Click the "Advanced" tab
   - Click "Environment Variables" button at the bottom

3. **Create New User Variable:**
   - In the "User variables" section, click "New"
   - Variable name: `CLAUDE_CODE_GIT_BASH_PATH`
   - Variable value: Full path to bash.exe (e.g., `C:\Program Files\Git\bin\bash.exe`)
   - Click "OK"

4. **Apply Changes:**
   - Click "OK" on all open dialogs
   - **Important:** Close and reopen any terminals, command prompts, or IDEs for changes to take effect

### Method 2: Using PowerShell (Permanent - User Level)

Run PowerShell as Administrator and execute:

```powershell
# Replace with your actual bash.exe path
$bashPath = "C:\Program Files\Git\bin\bash.exe"

# Verify the path exists
if (Test-Path $bashPath) {
    [System.Environment]::SetEnvironmentVariable(
        "CLAUDE_CODE_GIT_BASH_PATH",
        $bashPath,
        [System.EnvironmentVariableTarget]::User
    )
    Write-Host "Environment variable set successfully!" -ForegroundColor Green
    Write-Host "Please restart your terminal/IDE for changes to take effect." -ForegroundColor Yellow
} else {
    Write-Host "Error: bash.exe not found at $bashPath" -ForegroundColor Red
    Write-Host "Please verify the path and try again." -ForegroundColor Red
}
```

### Method 3: Using PowerShell (Permanent - System Level)

For system-wide configuration, run PowerShell as Administrator:

```powershell
# Replace with your actual bash.exe path
$bashPath = "C:\Program Files\Git\bin\bash.exe"

# Verify the path exists
if (Test-Path $bashPath) {
    [System.Environment]::SetEnvironmentVariable(
        "CLAUDE_CODE_GIT_BASH_PATH",
        $bashPath,
        [System.EnvironmentVariableTarget]::Machine
    )
    Write-Host "System-wide environment variable set successfully!" -ForegroundColor Green
    Write-Host "Please restart your terminal/IDE for changes to take effect." -ForegroundColor Yellow
} else {
    Write-Host "Error: bash.exe not found at $bashPath" -ForegroundColor Red
    Write-Host "Please verify the path and try again." -ForegroundColor Red
}
```

### Method 4: Using Command Prompt (Permanent - User Level)

```cmd
setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
```

**Note:** Replace the path with your actual bash.exe location.

### Method 5: Temporary (Current Session Only)

If you want to test before making it permanent:

**PowerShell:**
```powershell
$env:CLAUDE_CODE_GIT_BASH_PATH = "C:\Program Files\Git\bin\bash.exe"
```

**Command Prompt:**
```cmd
set CLAUDE_CODE_GIT_BASH_PATH=C:\Program Files\Git\bin\bash.exe
```

**Note:** This only works for the current terminal session.

## Verify Configuration

### Automated Verification

Run the provided validation script:

```powershell
.\validate-setup.ps1
```

The script will check:
- ✅ Git Bash installation
- ✅ Environment variable configuration
- ✅ Bash execution
- ✅ Common issues

### Manual Verification

**Step 1: Check Environment Variable**

PowerShell:
```powershell
$env:CLAUDE_CODE_GIT_BASH_PATH
```

Command Prompt:
```cmd
echo %CLAUDE_CODE_GIT_BASH_PATH%
```

Expected output: Path to bash.exe (e.g., `C:\Program Files\Git\bin\bash.exe`)

**Step 2: Test Bash Execution**

PowerShell:
```powershell
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

Command Prompt:
```cmd
"%CLAUDE_CODE_GIT_BASH_PATH%" --version
```

Expected output: Bash version information (e.g., `GNU bash, version 5.x.x...`)

**Step 3: Test Basic Commands**

PowerShell:
```powershell
& $env:CLAUDE_CODE_GIT_BASH_PATH -c "echo 'Hello from Bash!'"
```

Expected output: `Hello from Bash!`

## Troubleshooting

### Issue: Environment variable not found

**Symptoms:**
- Running `$env:CLAUDE_CODE_GIT_BASH_PATH` returns nothing or empty

**Solutions:**
1. Verify you set the environment variable correctly
2. Close and reopen your terminal/IDE
3. Restart your computer if the issue persists
4. Check both User and System environment variables in System Properties

### Issue: bash.exe not found at specified path

**Symptoms:**
- Error: "The system cannot find the path specified"
- Error: "bash.exe is not recognized"

**Solutions:**
1. Verify bash.exe exists at the specified location
2. Check for typos in the path
3. Ensure you're using the full path including `\bash.exe` at the end
4. Try searching for bash.exe again using the methods above
5. Reinstall Git for Windows if necessary

### Issue: Permission denied

**Symptoms:**
- Error: "Access is denied"
- Error: "Permission denied"

**Solutions:**
1. Run PowerShell/Command Prompt as Administrator
2. Check file permissions on bash.exe
3. Verify your user account has execute permissions

### Issue: Changes not taking effect

**Symptoms:**
- Environment variable is set but Claude Code still doesn't work
- Old configuration persists

**Solutions:**
1. **Restart your terminal/command prompt** - This is the most common fix
2. **Restart your IDE** (VS Code, etc.) if using Claude Code through an IDE
3. **Restart Windows** - Environment variable changes may require a full restart
4. Verify the variable is set in the correct scope (User vs System)
5. Check for conflicting environment variables

### Issue: Git Bash installed but bash.exe missing

**Symptoms:**
- Git is installed but bash.exe cannot be found
- Git commands work but bash.exe doesn't exist

**Solutions:**
1. You may have installed Git without Git Bash
2. Reinstall Git for Windows and ensure "Git Bash Here" option is selected
3. Choose "Use Git and optional Unix tools from the Command Prompt" during installation

### Issue: Multiple Git installations

**Symptoms:**
- Multiple bash.exe locations found
- Confusion about which one to use

**Solutions:**
1. Use the most recent installation (check version numbers)
2. Use the installation in `C:\Program Files\Git\` (standard location)
3. Uninstall older Git installations to avoid conflicts

### Issue: Path contains spaces causing issues

**Symptoms:**
- Errors when path contains spaces (e.g., "Program Files")

**Solutions:**
1. When using the path in commands, always use quotes:
   - PowerShell: `& "$env:CLAUDE_CODE_GIT_BASH_PATH" --version`
   - Command Prompt: `"%CLAUDE_CODE_GIT_BASH_PATH%" --version`
2. The environment variable itself doesn't need quotes when setting it

### Issue: Claude Code still not working after setup

**Symptoms:**
- Environment variable is set correctly
- bash.exe works when tested manually
- Claude Code still reports issues

**Solutions:**
1. **Restart your IDE/editor completely** (not just reload window)
2. **Restart Windows** to ensure all processes pick up the new environment
3. Check Claude Code logs for specific error messages
4. Verify you're using the latest version of Claude Code
5. Try temporarily adding Git\bin to your system PATH as an alternative:
   ```powershell
   # User level
   $currentPath = [System.Environment]::GetEnvironmentVariable("Path", [System.EnvironmentVariableTarget]::User)
   $gitBinPath = "C:\Program Files\Git\bin"
   if ($currentPath -notlike "*$gitBinPath*") {
       [System.Environment]::SetEnvironmentVariable("Path", "$currentPath;$gitBinPath", [System.EnvironmentVariableTarget]::User)
   }
   ```

## Verification Checklist

Use this checklist to ensure everything is set up correctly:

- [ ] Git for Windows is installed
- [ ] bash.exe exists at a known location
- [ ] `CLAUDE_CODE_GIT_BASH_PATH` environment variable is set
- [ ] Environment variable points to the correct bash.exe path
- [ ] Terminal/IDE has been restarted
- [ ] `bash --version` command works
- [ ] Validation script runs successfully
- [ ] Claude Code launches without Git Bash errors

## Quick Reference

### Common bash.exe Locations
```
C:\Program Files\Git\bin\bash.exe
C:\Program Files (x86)\Git\bin\bash.exe
C:\Users\<Username>\AppData\Local\Programs\Git\bin\bash.exe
```

### Set Environment Variable (Quick Copy-Paste)
```powershell
# PowerShell - Run as Administrator
[System.Environment]::SetEnvironmentVariable(
    "CLAUDE_CODE_GIT_BASH_PATH",
    "C:\Program Files\Git\bin\bash.exe",
    [System.EnvironmentVariableTarget]::User
)
```

### Verify Setup (Quick Copy-Paste)
```powershell
# PowerShell
Write-Host "Environment Variable: $env:CLAUDE_CODE_GIT_BASH_PATH"
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

## Additional Resources

- Git for Windows Download: https://git-scm.com/downloads/win
- Git for Windows Documentation: https://gitforwindows.org/
- Windows Environment Variables Guide: https://learn.microsoft.com/en-us/windows/win32/procthread/environment-variables

## Getting Help

If you continue to experience issues after following this guide:

1. Run the validation script and save the output
2. Check the troubleshooting section for your specific error
3. Verify all steps in the verification checklist
4. Document your specific error messages
5. Note your Windows version and Git version

## Summary

To successfully set up Claude Code on Windows:

1. ✅ Install Git for Windows (includes Git Bash)
2. ✅ Find your bash.exe location
3. ✅ Set `CLAUDE_CODE_GIT_BASH_PATH` environment variable
4. ✅ Restart your terminal/IDE
5. ✅ Run validation script to confirm
6. ✅ Start using Claude Code!

Remember: **Always restart your terminal/IDE after setting environment variables!**
