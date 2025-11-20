# Claude Code Windows Troubleshooting Guide

Quick reference guide for common issues when setting up Claude Code with Git Bash on Windows.

## Quick Diagnostics

Run these commands first to identify your issue:

```powershell
# Check if environment variable is set
$env:CLAUDE_CODE_GIT_BASH_PATH

# Test if bash exists and works
& $env:CLAUDE_CODE_GIT_BASH_PATH --version

# Run full validation
.\validate-setup.ps1
```

## Common Issues & Solutions

### Issue 1: "Environment variable not found"

**Symptoms:**
```powershell
PS> $env:CLAUDE_CODE_GIT_BASH_PATH
PS>  # (empty output)
```

**Solutions:**

1. **Set the environment variable:**
   ```powershell
   [System.Environment]::SetEnvironmentVariable(
       'CLAUDE_CODE_GIT_BASH_PATH',
       'C:\Program Files\Git\bin\bash.exe',
       [System.EnvironmentVariableTarget]::User
   )
   ```

2. **Restart your terminal** - Environment variables require a terminal restart

3. **Use the quick setup script:**
   ```powershell
   .\quick-setup.ps1
   ```

4. **Verify the variable was set:**
   - Open System Properties (Win+R → `sysdm.cpl`)
   - Click Advanced → Environment Variables
   - Look for `CLAUDE_CODE_GIT_BASH_PATH` in User or System variables

---

### Issue 2: "bash.exe not found at path"

**Symptoms:**
```
Error: The system cannot find the path specified
```

**Solutions:**

1. **Find the correct bash.exe location:**
   ```powershell
   # Search common locations
   $paths = @(
       "C:\Program Files\Git\bin\bash.exe",
       "C:\Program Files (x86)\Git\bin\bash.exe",
       "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe"
   )
   $paths | Where-Object { Test-Path $_ }
   ```

2. **Update the environment variable** with the correct path

3. **Check for typos:**
   - Must end with `\bash.exe`
   - Use backslashes `\`, not forward slashes `/`
   - No extra spaces at beginning or end

4. **Verify file exists:**
   ```powershell
   Test-Path "C:\Program Files\Git\bin\bash.exe"
   ```

---

### Issue 3: "Git Bash not installed"

**Symptoms:**
- bash.exe cannot be found anywhere
- Git commands don't work

**Solutions:**

1. **Install Git for Windows:**
   - Download: https://git-scm.com/downloads/win
   - Run installer with default options
   - Ensure "Git Bash Here" is selected
   - Restart computer after installation

2. **Verify installation:**
   ```powershell
   git --version
   ```

3. **Run quick setup after installing:**
   ```powershell
   .\quick-setup.ps1
   ```

---

### Issue 4: "Changes not taking effect"

**Symptoms:**
- Environment variable is set but Claude Code still has errors
- Old configuration persists

**Solutions:**

1. **Restart in this order:**
   - Close all terminals/command prompts
   - If using VS Code or IDE: File → Exit (completely close)
   - Reopen terminal/IDE

2. **If step 1 doesn't work, restart Windows:**
   - Some environment changes require a full system restart

3. **Verify the variable in a new terminal:**
   ```powershell
   $env:CLAUDE_CODE_GIT_BASH_PATH
   ```

4. **Check current session vs saved value:**
   ```powershell
   # Current session
   $env:CLAUDE_CODE_GIT_BASH_PATH
   
   # Saved user-level
   [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User')
   
   # Saved system-level
   [System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine')
   ```

---

### Issue 5: "Permission denied"

**Symptoms:**
```
Error: Access is denied
Error: Permission denied
```

**Solutions:**

1. **Run PowerShell as Administrator:**
   - Right-click PowerShell icon
   - Select "Run as Administrator"
   - Run setup commands again

2. **Check file permissions:**
   ```powershell
   Get-Acl "C:\Program Files\Git\bin\bash.exe" | Format-List
   ```

3. **Verify antivirus isn't blocking:**
   - Temporarily disable antivirus
   - Test if bash.exe runs
   - Add exception for Git directory if needed

4. **Run from user directory instead:**
   - If Git is installed in Program Files and you lack permissions
   - Reinstall Git for current user only (in AppData\Local)

---

### Issue 6: "Using WSL bash instead of Git Bash"

**Symptoms:**
- bash.exe exists at `C:\Windows\System32\bash.exe`
- Different bash behavior than expected

**Solutions:**

1. **Set environment variable to Git Bash explicitly:**
   ```powershell
   # NOT this (WSL bash):
   # C:\Windows\System32\bash.exe
   
   # Use this (Git Bash):
   [System.Environment]::SetEnvironmentVariable(
       'CLAUDE_CODE_GIT_BASH_PATH',
       'C:\Program Files\Git\bin\bash.exe',
       [System.EnvironmentVariableTarget]::User
   )
   ```

2. **Verify you're using Git Bash:**
   ```powershell
   & $env:CLAUDE_CODE_GIT_BASH_PATH --version
   # Should show: GNU bash, version X.X.X...
   ```

---

### Issue 7: "Multiple Git installations"

**Symptoms:**
- Found bash.exe in multiple locations
- Unsure which one to use

**Solutions:**

1. **Check versions:**
   ```powershell
   & "C:\Program Files\Git\bin\bash.exe" --version
   & "C:\Program Files (x86)\Git\bin\bash.exe" --version
   ```

2. **Use the most recent version:**
   - Typically in `C:\Program Files\Git\bin\bash.exe`
   - Check version numbers and choose higher version

3. **Uninstall old installations:**
   - Control Panel → Programs and Features
   - Uninstall older Git for Windows versions
   - Keep only the latest installation

4. **Recommended path priority:**
   1. `C:\Program Files\Git\bin\bash.exe` (64-bit, preferred)
   2. `C:\Program Files (x86)\Git\bin\bash.exe` (32-bit)
   3. User AppData installation (portable installs)

---

### Issue 8: "Path contains spaces causing errors"

**Symptoms:**
- Errors related to path parsing
- Works without quotes, fails with quotes (or vice versa)

**Solutions:**

1. **When setting environment variable, don't use quotes:**
   ```powershell
   # Correct:
   [System.Environment]::SetEnvironmentVariable(
       'CLAUDE_CODE_GIT_BASH_PATH',
       'C:\Program Files\Git\bin\bash.exe',
       [System.EnvironmentVariableTarget]::User
   )
   
   # Incorrect (no extra quotes needed):
   # "C:\Program Files\Git\bin\bash.exe"
   ```

2. **When executing, use quotes if path has spaces:**
   ```powershell
   # Correct:
   & $env:CLAUDE_CODE_GIT_BASH_PATH --version
   # or
   & "C:\Program Files\Git\bin\bash.exe" --version
   ```

---

### Issue 9: "Bash executes but commands fail"

**Symptoms:**
- `bash.exe --version` works
- Other bash commands fail or behave oddly

**Solutions:**

1. **Test basic command:**
   ```powershell
   & $env:CLAUDE_CODE_GIT_BASH_PATH -c "echo test"
   ```

2. **Verify Git installation is complete:**
   ```powershell
   & $env:CLAUDE_CODE_GIT_BASH_PATH -c "git --version"
   ```

3. **Reinstall Git for Windows:**
   - Uninstall current Git
   - Download fresh installer
   - Install with default options

4. **Check for corrupted installation:**
   ```powershell
   # Check if other Git tools exist
   Test-Path "C:\Program Files\Git\cmd\git.exe"
   Test-Path "C:\Program Files\Git\bin\sh.exe"
   ```

---

### Issue 10: "Claude Code still doesn't work after setup"

**Symptoms:**
- All validation checks pass
- bash.exe works fine
- Claude Code still reports errors

**Solutions:**

1. **Complete restart sequence:**
   ```
   1. Save all work
   2. Close Claude Code / IDE completely
   3. Close all terminals
   4. Restart Windows
   5. Reopen and test
   ```

2. **Check Claude Code version:**
   - Ensure you're using the latest version
   - Update Claude Code if available

3. **Verify in Claude Code settings:**
   - Check if Claude Code has its own bash path setting
   - Ensure no conflicting configuration

4. **Try adding Git to PATH (alternative solution):**
   ```powershell
   $currentPath = [System.Environment]::GetEnvironmentVariable('Path', 'User')
   $gitBinPath = 'C:\Program Files\Git\bin'
   if ($currentPath -notlike "*$gitBinPath*") {
       [System.Environment]::SetEnvironmentVariable(
           'Path',
           "$currentPath;$gitBinPath",
           [System.EnvironmentVariableTarget]::User
       )
   }
   ```

5. **Check Claude Code logs:**
   - Look for specific error messages
   - May indicate a different issue

---

## Diagnostic Commands Reference

### System Information
```powershell
# Windows version
Get-ComputerInfo | Select-Object WindowsVersion, OsArchitecture

# PowerShell version
$PSVersionTable.PSVersion
```

### Git and Bash Information
```powershell
# Check Git installation
git --version
Get-Command git

# Find all bash.exe locations
Get-ChildItem -Path "C:\" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object FullName

# Check bash version
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

### Environment Variables
```powershell
# Current session
$env:CLAUDE_CODE_GIT_BASH_PATH

# Saved user-level
[System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User')

# Saved system-level  
[System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine')

# All environment variables
Get-ChildItem Env: | Where-Object { $_.Name -like "*GIT*" -or $_.Name -like "*BASH*" }
```

### Path Verification
```powershell
# Check if file exists
Test-Path $env:CLAUDE_CODE_GIT_BASH_PATH

# Get file details
Get-Item $env:CLAUDE_CODE_GIT_BASH_PATH | Format-List

# Check execute permissions
(Get-Acl $env:CLAUDE_CODE_GIT_BASH_PATH).Access | Format-Table
```

---

## Getting Unstuck

If you've tried everything and still have issues:

### Full Reset Procedure

1. **Uninstall Git for Windows:**
   ```
   Control Panel → Programs → Uninstall Git
   ```

2. **Remove environment variables:**
   ```powershell
   [System.Environment]::SetEnvironmentVariable(
       'CLAUDE_CODE_GIT_BASH_PATH',
       $null,
       [System.EnvironmentVariableTarget]::User
   )
   ```

3. **Restart Windows**

4. **Fresh install Git for Windows:**
   - Download from https://git-scm.com/downloads/win
   - Run installer with default options
   - Restart Windows

5. **Run quick setup:**
   ```powershell
   .\quick-setup.ps1
   ```

6. **Verify:**
   ```powershell
   .\validate-setup.ps1
   ```

---

## Still Need Help?

### Information to Gather

Before seeking help, collect this information:

1. **Run validation script:**
   ```powershell
   .\validate-setup.ps1 > validation-output.txt
   ```

2. **System information:**
   ```powershell
   Get-ComputerInfo | Select-Object WindowsVersion, OsArchitecture > system-info.txt
   ```

3. **Current configuration:**
   ```powershell
   @"
   Environment Variable (Current): $env:CLAUDE_CODE_GIT_BASH_PATH
   Environment Variable (User): $([System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User'))
   Environment Variable (System): $([System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine'))
   Bash Test: $(& $env:CLAUDE_CODE_GIT_BASH_PATH --version 2>&1 | Select-Object -First 1)
   "@ > config-info.txt
   ```

4. **Document exact error messages** you're seeing

5. **Note what steps you've already tried**

---

## Quick Fixes Summary

| Problem | Quick Fix |
|---------|-----------|
| Variable not set | Run `.\quick-setup.ps1` |
| Wrong path | Find bash.exe, update variable |
| Changes not applied | Restart terminal/IDE/Windows |
| Permission error | Run PowerShell as Administrator |
| Git not installed | Install from git-scm.com |
| Multiple bash versions | Use `C:\Program Files\Git\bin\bash.exe` |
| WSL conflict | Set variable explicitly to Git bash |
| Still not working | Full reset procedure |

---

## See Also

- [WINDOWS_SETUP.md](WINDOWS_SETUP.md) - Complete setup guide
- [CHECKLIST.md](CHECKLIST.md) - Setup checklist
- [README.md](README.md) - Overview and quick start

---

**Remember:** Most issues are resolved by:
1. Setting the environment variable correctly
2. Restarting your terminal/IDE
3. Restarting Windows if needed

The validation script (`.\validate-setup.ps1`) is your friend - run it often!
