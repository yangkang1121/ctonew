# Quick Start Guide - Claude Code Git-Bash Setup

This is a condensed quick-start guide. For comprehensive instructions, see [README.md](../README.md).

## 30-Second Setup

### Step 1: Install Git for Windows
Download and install from: [https://git-scm.com/downloads/win](https://git-scm.com/downloads/win)

### Step 2: Set Environment Variable

**PowerShell** (copy and paste):
```powershell
[System.Environment]::SetEnvironmentVariable('CLAUDE_CODE_GIT_BASH_PATH', 'C:\Program Files\Git\bin\bash.exe', 'User')
```

**Command Prompt** (copy and paste):
```cmd
setx CLAUDE_CODE_GIT_BASH_PATH "C:\Program Files\Git\bin\bash.exe"
```

### Step 3: Restart
- Close and reopen your terminal
- Restart Claude Code

### Step 4: Verify
```powershell
.\verify-setup.ps1
```

## Common Paths

Try these if the default path doesn't work:

| Path | When to Use |
|------|-------------|
| `C:\Program Files\Git\bin\bash.exe` | Default 64-bit installation |
| `C:\Program Files (x86)\Git\bin\bash.exe` | 32-bit installation |
| `%LOCALAPPDATA%\Programs\Git\bin\bash.exe` | User-only installation |

## Quick Troubleshooting

**Problem:** Variable not recognized  
**Fix:** Restart terminal and Claude Code

**Problem:** bash.exe not found  
**Fix:** Install Git for Windows first

**Problem:** Still not working  
**Fix:** Run `.\verify-setup.ps1` for detailed diagnostics

## Need More Help?

- Full guide: [README.md](../README.md)
- Troubleshooting: [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
