# Claude Code Git-Bash Setup Checklist

Use this checklist to ensure your Claude Code git-bash configuration is complete and correct.

## Pre-Installation Checklist

- [ ] Running Windows 10 or Windows 11
- [ ] Have administrator privileges (or can install for current user only)
- [ ] Internet connection available for downloading Git for Windows
- [ ] At least 500MB free disk space for Git installation

## Installation Checklist

### Git for Windows Installation

- [ ] Downloaded Git for Windows from [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win)
- [ ] Verified the download (optional but recommended)
- [ ] Ran the installer
- [ ] Completed installation wizard
- [ ] Note installation path: ________________

**Common installation paths:**
- [ ] `C:\Program Files\Git\` (most common)
- [ ] `C:\Program Files (x86)\Git\`
- [ ] `C:\Users\<Username>\AppData\Local\Programs\Git\`
- [ ] Other: ________________

### Verify Git-Bash Installation

Open a new Command Prompt or PowerShell and test:

- [ ] Run: `bash --version`
- [ ] Output shows GNU bash version
- [ ] No "command not found" error

**If bash not found in PATH, continue with environment variable setup.**

## Environment Variable Setup Checklist

### Option 1: GUI Method (Recommended for Beginners)

- [ ] Opened Environment Variables dialog:
  - [ ] Method A: Win + X → System → Advanced system settings → Environment Variables
  - [ ] Method B: Win + R → `sysdm.cpl` → Advanced tab → Environment Variables

- [ ] Clicked "New..." under:
  - [ ] User variables (for current user only) **OR**
  - [ ] System variables (for all users - requires admin)

- [ ] Entered variable details:
  - [ ] Variable name: `CLAUDE_CODE_GIT_BASH_PATH`
  - [ ] Variable value: Full path to bash.exe
  - [ ] Example: `C:\Program Files\Git\bin\bash.exe`

- [ ] Clicked OK on all dialogs
- [ ] Closed any open terminal windows
- [ ] Opened a new terminal to load the new variable

### Option 2: PowerShell Method

- [ ] Opened PowerShell
- [ ] Ran command (choose one):
  ```powershell
  # For current user (no admin required)
  [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
  
  # OR for all users (requires admin)
  [System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'Machine')
  ```
- [ ] Verified no errors in output
- [ ] Closed PowerShell window
- [ ] Opened new PowerShell to test

### Option 3: Command Prompt Method

- [ ] Opened Command Prompt
- [ ] Ran command (choose one):
  ```cmd
  rem For current user
  setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
  
  rem OR for all users (requires admin CMD)
  setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe" /M
  ```
- [ ] Saw "SUCCESS: Specified value was saved" message
- [ ] Closed Command Prompt
- [ ] Opened new Command Prompt to test

## Verification Checklist

### Basic Verification

**In PowerShell:**
- [ ] Run: `$env:CLAUDE_CODE_GIT_BASH_PATH`
- [ ] Output shows correct path to bash.exe
- [ ] Path doesn't have typos or extra spaces

**Test bash execution:**
- [ ] Run: `& $env:CLAUDE_CODE_GIT_BASH_PATH --version`
- [ ] Output shows bash version
- [ ] No errors displayed

### Automated Verification

- [ ] Downloaded/located `verify-setup.ps1` or `verify-setup.bat`
- [ ] Ran the verification script:
  - [ ] PowerShell: `.\verify-setup.ps1`
  - [ ] Command Prompt: `verify-setup.bat`
- [ ] All tests passed (green checkmarks)
- [ ] No critical failures (red X marks)

**Script results:**
- [ ] Test 1: Bash in PATH - Passed/Warning
- [ ] Test 2: Environment variable set - Passed
- [ ] Test 3: Git-bash installations found - Passed
- [ ] Test 4: Bash executable works - Passed
- [ ] Test 5: No WSL conflicts - Passed

## Claude Code Testing Checklist

- [ ] Claude Code is completely closed (check Task Manager if unsure)
- [ ] Restarted Claude Code
- [ ] Tested basic Claude Code functionality
- [ ] No bash-related errors in Claude Code
- [ ] Claude Code commands execute successfully

## Common Issues Checklist

If you encounter issues, check these:

### Environment Variable Issues
- [ ] Variable name is exactly: `CLAUDE_CODE_GIT_BASH_PATH`
- [ ] Variable value has `.exe` extension
- [ ] Path is enclosed in quotes if it contains spaces
- [ ] Variable is set at User or Machine level (not just current session)
- [ ] Restarted terminal/application after setting variable

### Path Issues
- [ ] File actually exists at specified path
- [ ] No typos in path (common: `Progam` vs `Program`)
- [ ] Using forward slashes or backslashes correctly
- [ ] Not pointing to WSL bash (`C:\Windows\System32\bash.exe`)
- [ ] Path includes `\bin\bash.exe` at the end

### Execution Issues
- [ ] Have permission to execute bash.exe
- [ ] Antivirus not blocking bash.exe
- [ ] Git installation is complete (not corrupted)
- [ ] Using 64-bit bash on 64-bit Windows (or 32-bit on 32-bit)

## Post-Setup Checklist

- [ ] Documented the bash path you're using
- [ ] Bookmarked troubleshooting guide
- [ ] Know how to run verification script
- [ ] Understand how to update variable if Git is reinstalled

## Future Maintenance Checklist

Recheck configuration after:

- [ ] Windows updates
- [ ] Git for Windows updates/reinstallation
- [ ] Claude Code updates
- [ ] Moving to a new computer (need to set up again)

## Success Criteria

Your setup is complete when:

- [ ] ✅ Git-bash is installed
- [ ] ✅ `CLAUDE_CODE_GIT_BASH_PATH` environment variable is set
- [ ] ✅ Variable persists across terminal sessions
- [ ] ✅ Bash executes successfully: `bash --version` works
- [ ] ✅ Verification script passes all tests
- [ ] ✅ Claude Code runs without bash-related errors

## Troubleshooting Resources

If any checklist items failed:

- [ ] Reviewed main README.md
- [ ] Consulted TROUBLESHOOTING.md
- [ ] Ran diagnostic script
- [ ] Checked system requirements
- [ ] Verified Git installation is complete

## Notes Section

Use this space to record your specific configuration:

**Installation Path:**
```
_________________________________________________
```

**Environment Variable Set At:**
- [ ] User level
- [ ] Machine level

**Date Configured:** _______________

**Git Version:** _______________

**Windows Version:** _______________

**Any Special Configurations:**
```
_________________________________________________
_________________________________________________
_________________________________________________
```

## Support Resources

- **Main Setup Guide:** [README.md](../README.md)
- **Quick Start:** [QUICK-START.md](QUICK-START.md)
- **Detailed Troubleshooting:** [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
- **Git for Windows:** [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win)
- **Windows Environment Variables:** [Microsoft Docs](https://docs.microsoft.com/en-us/windows/win32/procthread/environment-variables)

---

**Checklist Version:** 1.0.0  
**Last Updated:** 2024

---

## Print-Friendly Version

This checklist can be printed for reference during setup:

1. Print this document
2. Check off items as you complete them
3. Keep for future reference
4. Use the Notes section to record your configuration

Good luck with your Claude Code setup!
