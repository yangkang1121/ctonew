# Claude Code Windows Git-Bash Setup Guide

This guide helps Windows users configure Claude Code to work with git-bash.

> 📚 **New to this guide?** See [DOCUMENTATION-INDEX.md](DOCUMENTATION-INDEX.md) for all available resources and how to navigate them.

## Overview

Claude Code on Windows requires git-bash to function properly. If git-bash is installed but not in your system PATH, you need to configure the `CLAUDE_CODE_GIT_BASH_PATH` environment variable to point to your `bash.exe` location.

## Prerequisites

- **Git for Windows** (includes git-bash): Download from [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win)
- Windows 10 or later (Windows 11 recommended)
- Administrator privileges (for system-wide installation)

## Quick Setup

### Step 1: Verify Git-Bash Installation

First, check if git-bash is already installed and accessible:

1. Open PowerShell or Command Prompt
2. Run: `bash --version`

**If successful:** Git-bash is in your PATH and you're ready to use Claude Code!

**If error:** Continue to Step 2 to configure the environment variable.

### Step 2: Locate bash.exe

Git-bash is typically installed in one of these locations:

- `C:\Program Files\Git\bin\bash.exe` (default 64-bit installation)
- `C:\Program Files (x86)\Git\bin\bash.exe` (32-bit installation)
- `C:\Users\<YourUsername>\AppData\Local\Programs\Git\bin\bash.exe` (user-only installation)

**To find your bash.exe location:**

**Method 1: File Explorer**
1. Open File Explorer
2. Navigate to `C:\Program Files\Git\bin\`
3. Look for `bash.exe`
4. Copy the full path by clicking the address bar

**Method 2: PowerShell**
```powershell
# Search for bash.exe
Get-ChildItem -Path "C:\" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object FullName
```

**Method 3: Command Prompt**
```cmd
where /R "C:\Program Files" bash.exe
```

### Step 3: Set Environment Variable

You have two options to set the `CLAUDE_CODE_GIT_BASH_PATH` environment variable:

#### Option A: Using System Properties (GUI - Recommended for Beginners)

1. **Open Environment Variables Dialog:**
   - Press `Win + X` and select "System"
   - Click "Advanced system settings" on the right
   - Click "Environment Variables..." button at the bottom

   *OR* quickly via Run dialog:
   - Press `Win + R`
   - Type: `sysdm.cpl`
   - Press Enter
   - Go to "Advanced" tab
   - Click "Environment Variables..."

2. **Add the Variable:**
   - **For current user only:** Click "New..." under "User variables"
   - **For all users:** Click "New..." under "System variables" (requires admin rights)

3. **Enter the Details:**
   - Variable name: `CLAUDE_CODE_GIT_BASH_PATH`
   - Variable value: `C:\Program Files\Git\bin\bash.exe` (or your actual path)
   - Click "OK" on all dialogs

4. **Restart Applications:**
   - Close and reopen any PowerShell/CMD windows
   - Restart any applications that need to use Claude Code

#### Option B: Using PowerShell (Quick Method)

**For current user:**
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
```

**For all users (run PowerShell as Administrator):**
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'Machine')
```

**Verify the variable was set:**
```powershell
[System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'User')
# or for system-wide:
[System.Environment]::GetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'Machine')
```

#### Option C: Using Command Prompt (Alternative)

**For current user:**
```cmd
setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
```

**For all users (run CMD as Administrator):**
```cmd
setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe" /M
```

> **Note:** `setx` changes take effect in new command prompt sessions, not the current one.

### Step 4: Verify Configuration

Run the validation script to ensure everything is set up correctly:

**PowerShell:**
```powershell
.\verify-setup.ps1
```

**Command Prompt:**
```cmd
verify-setup.bat
```

Or manually verify:

```powershell
# Check environment variable
$env:CLAUDE_CODE_GIT_BASH_PATH

# Test bash execution
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

## Validation Scripts

This repository includes two validation scripts:

- **verify-setup.ps1** - PowerShell script (recommended)
- **verify-setup.bat** - Batch script for Command Prompt

These scripts will:
- ✅ Check if git-bash is installed
- ✅ Verify the `CLAUDE_CODE_GIT_BASH_PATH` environment variable
- ✅ Test bash execution
- ✅ Provide troubleshooting suggestions

## Common Installation Paths Reference

| Installation Type | Typical Path |
|------------------|--------------|
| Default (64-bit) | `C:\Program Files\Git\bin\bash.exe` |
| 32-bit System | `C:\Program Files (x86)\Git\bin\bash.exe` |
| User Installation | `C:\Users\<Username>\AppData\Local\Programs\Git\bin\bash.exe` |
| Portable Git | `<PortableGitFolder>\bin\bash.exe` |
| Scoop Package Manager | `C:\Users\<Username>\scoop\apps\git\current\bin\bash.exe` |
| Chocolatey | `C:\Program Files\Git\bin\bash.exe` |

## Troubleshooting

### Issue: "bash.exe not found" error

**Solutions:**
1. Verify git-bash is installed: Visit [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win)
2. Check the path is correct (no typos)
3. Ensure you're using the full path to `bash.exe`, not just the directory

### Issue: Environment variable not recognized

**Solutions:**
1. Restart your terminal/application after setting the variable
2. Log out and log back into Windows
3. Verify the variable is set correctly:
   ```powershell
   Get-ChildItem Env: | Where-Object {$_.Name -like "*CLAUDE*"}
   ```

### Issue: "Access Denied" when setting system variables

**Solutions:**
1. Run PowerShell or Command Prompt as Administrator
2. Use User variables instead of System variables (doesn't require admin rights)

### Issue: Git-bash works in Terminal but not in Claude Code

**Solutions:**
1. Completely restart Claude Code
2. Check if Claude Code process is running in Task Manager and end it
3. Verify the environment variable is set at User or System level (not just in current session)
4. Try setting the variable at both User and System level

### Issue: Space in path causing problems

**Solutions:**
1. Always use quotes around paths with spaces:
   ```powershell
   "C:\Program Files\Git\bin\bash.exe"
   ```
2. When using setx, the quotes are important:
   ```cmd
   setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
   ```

### Issue: Using WSL bash instead of git-bash

**Important:** Claude Code requires git-bash (from Git for Windows), not WSL bash. Make sure you're pointing to the Git for Windows installation, not `/usr/bin/bash` from WSL.

## Additional Resources

- **Git for Windows Documentation:** [https://git-scm.com/doc](https://git-scm.com/doc)
- **Detailed Troubleshooting Guide:** See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)
- **Windows Environment Variables Guide:** [Microsoft Docs](https://docs.microsoft.com/en-us/windows/win32/procthread/environment-variables)

## Testing Claude Code

After completing the setup:

1. Restart Claude Code completely
2. Try executing a basic Claude Code command
3. If issues persist, run the validation script and check the troubleshooting guide

## FAQ

**Q: Do I need to restart my computer after setting the environment variable?**  
A: No, but you need to restart any applications that were open before you set the variable.

**Q: Should I add git-bash to PATH instead of using the environment variable?**  
A: You can do either. Adding Git's bin folder to PATH is a good solution, but the environment variable gives Claude Code explicit control.

**Q: Can I use WSL (Windows Subsystem for Linux) instead?**  
A: No, Claude Code specifically requires git-bash from Git for Windows.

**Q: What if I have multiple versions of Git installed?**  
A: Point to the one you want Claude Code to use. Typically, use the most recent version.

**Q: Is this configuration per-user or system-wide?**  
A: You can choose either when setting the environment variable. Per-user doesn't require admin rights.

**Q: How do I unset the environment variable if needed?**  
A: Use the same GUI or PowerShell method:
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', $null, 'User')
```

## Support

If you continue to experience issues after following this guide:

1. Run the validation script and note the output
2. Check the [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for detailed solutions
3. Ensure you're using the latest version of Git for Windows
4. Verify your Windows version is supported (Windows 10/11)

---

**Version:** 1.0.0  
**Last Updated:** 2024
