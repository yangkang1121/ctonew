# Claude Code Windows Setup Checklist

Use this checklist to verify your Claude Code Git Bash setup is complete and working correctly.

## Pre-Setup Checklist

- [ ] I am running Windows 10 or Windows 11
- [ ] I have administrator access to my computer (if needed)
- [ ] I have downloaded this setup guide

## Installation Checklist

### Git for Windows Installation

- [ ] Downloaded Git for Windows from https://git-scm.com/downloads/win
- [ ] Ran the installer
- [ ] Selected "Git Bash Here" option during installation
- [ ] Completed installation successfully
- [ ] Restarted computer (optional but recommended)

### Locate bash.exe

- [ ] Found bash.exe using one of these methods:
  - [ ] PowerShell search command
  - [ ] Windows Search
  - [ ] Manual file browse
  - [ ] Git Bash Start Menu properties
- [ ] Noted the full path to bash.exe
- [ ] Verified the path is correct (file exists)

**My bash.exe location:**
```
_______________________________________________________
(Example: C:\Program Files\Git\bin\bash.exe)
```

### Set Environment Variable

Choose one method:

- [ ] **Method 1:** Set via System Properties
  - [ ] Opened System Properties (Win+R → sysdm.cpl)
  - [ ] Clicked Advanced tab → Environment Variables
  - [ ] Created new User variable
  - [ ] Variable name: `CLAUDE_CODE_GIT_BASH_PATH`
  - [ ] Variable value: [path to bash.exe]
  - [ ] Clicked OK on all dialogs

- [ ] **Method 2:** Set via PowerShell (User Level)
  - [ ] Opened PowerShell
  - [ ] Ran the SetEnvironmentVariable command
  - [ ] Received success message

- [ ] **Method 3:** Set via PowerShell (System Level)
  - [ ] Opened PowerShell as Administrator
  - [ ] Ran the SetEnvironmentVariable command
  - [ ] Received success message

- [ ] **Method 4:** Used quick-setup.ps1 script
  - [ ] Ran `.\quick-setup.ps1`
  - [ ] Script completed successfully

### Restart Applications

- [ ] Closed all open terminals/command prompts
- [ ] Reopened terminal/command prompt
- [ ] If using IDE (VS Code, etc.):
  - [ ] Completely closed the IDE
  - [ ] Reopened the IDE
- [ ] If issues persist:
  - [ ] Restarted Windows

## Verification Checklist

### Manual Verification

- [ ] Opened PowerShell or Command Prompt
- [ ] Checked environment variable is set:
  - PowerShell: `$env:CLAUDE_CODE_GIT_BASH_PATH`
  - Command Prompt: `echo %CLAUDE_CODE_GIT_BASH_PATH%`
- [ ] Output shows correct path to bash.exe

- [ ] Tested bash execution:
  - PowerShell: `& $env:CLAUDE_CODE_GIT_BASH_PATH --version`
  - Command Prompt: `"%CLAUDE_CODE_GIT_BASH_PATH%" --version`
- [ ] Output shows bash version information

- [ ] Tested bash commands:
  - PowerShell: `& $env:CLAUDE_CODE_GIT_BASH_PATH -c "echo 'Hello'"`
- [ ] Output shows "Hello"

### Automated Verification

- [ ] Ran validation script: `.\validate-setup.ps1`
- [ ] All checks passed (green checkmarks)
- [ ] No critical errors reported
- [ ] Script shows "SUCCESS" message

## Claude Code Usage Checklist

- [ ] Opened Claude Code application/extension
- [ ] No Git Bash errors displayed
- [ ] Claude Code functions normally
- [ ] Can execute commands without errors

## Troubleshooting Checklist

If issues occur, check these:

### Environment Variable Issues

- [ ] Verified variable name is exactly: `CLAUDE_CODE_GIT_BASH_PATH`
- [ ] Verified variable value has no extra spaces
- [ ] Verified path ends with `bash.exe`
- [ ] Verified path uses backslashes (\\) not forward slashes (/)
- [ ] Checked both User and System environment variables
- [ ] Restarted terminal/IDE after setting variable
- [ ] Restarted Windows if terminal restart didn't work

### bash.exe Issues

- [ ] Verified bash.exe file exists at the specified path
- [ ] Verified not using WSL bash (C:\Windows\System32\bash.exe)
- [ ] Verified using Git Bash (should be in Git\bin directory)
- [ ] Tested bash.exe executes without errors
- [ ] Checked file is not corrupted
- [ ] Reinstalled Git for Windows if necessary

### PATH Conflicts

- [ ] Checked for multiple Git installations
- [ ] Verified no conflicting bash in system PATH
- [ ] Ensured WSL bash is not interfering
- [ ] Selected correct Git installation if multiple exist

### Permission Issues

- [ ] Verified have read/execute permissions on bash.exe
- [ ] Tried running PowerShell as Administrator
- [ ] Checked antivirus is not blocking execution
- [ ] Verified Windows Defender exceptions if needed

## Post-Setup Checklist

- [ ] Setup is complete and verified
- [ ] Claude Code is working correctly
- [ ] Bookmarked or saved WINDOWS_SETUP.md for future reference
- [ ] Noted bash.exe location for future use
- [ ] Understand how to verify setup if issues arise later

## Common Installation Paths Reference

Check these locations if needed:

- [ ] `C:\Program Files\Git\bin\bash.exe` ← Most common
- [ ] `C:\Program Files (x86)\Git\bin\bash.exe`
- [ ] `C:\Users\[Username]\AppData\Local\Programs\Git\bin\bash.exe`

## Quick Reference Commands

### Check Environment Variable
```powershell
$env:CLAUDE_CODE_GIT_BASH_PATH
```

### Test Bash
```powershell
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

### Set Environment Variable
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', [System.EnvironmentVariableTarget]::User)
```

### Run Validation
```powershell
.\validate-setup.ps1
```

---

## Setup Status

**Setup Date:** _______________

**Setup Status:** 
- [ ] ✓ Complete and Working
- [ ] ⚠ Partial (needs troubleshooting)
- [ ] ✗ Not Started

**Notes:**
```
_______________________________________________________
_______________________________________________________
_______________________________________________________
```

---

## Need Help?

- [ ] Reviewed WINDOWS_SETUP.md troubleshooting section
- [ ] Ran validate-setup.ps1 for diagnostic information
- [ ] Checked all items in this checklist
- [ ] Verified Windows and Git versions are up to date

If you've completed all checklist items and still have issues, gather this information:
1. Output from `.\validate-setup.ps1`
2. Your bash.exe location
3. Your Windows version
4. Your Git version
5. Specific error messages

---

**Checklist Complete!** 🎉

If all items are checked and validation passes, you're ready to use Claude Code on Windows!
