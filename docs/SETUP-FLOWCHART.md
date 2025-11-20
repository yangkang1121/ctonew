# Claude Code Git-Bash Setup Flowchart

This visual guide helps you understand the setup process and decision points.

## Setup Decision Tree

```
┌─────────────────────────────────────┐
│  Do you have Git for Windows?      │
│                                     │
│  Test: Open CMD and run:           │
│  bash --version                     │
└──────────┬──────────────────────────┘
           │
           ├─ YES → Bash version shown
           │         ↓
           │    ┌─────────────────────────────────┐
           │    │ Is bash in your PATH?           │
           │    │ (Did the command work?)         │
           │    └──────┬──────────────────────────┘
           │           │
           │           ├─ YES → ┌──────────────────────────────┐
           │           │         │ Great! You're ready!         │
           │           │         │ Claude Code should work      │
           │           │         │ without configuration        │
           │           │         └──────────────────────────────┘
           │           │
           │           └─ NO →  ┌──────────────────────────────┐
           │                     │ Need to set environment      │
           │                     │ variable                     │
           │                     │ ↓                            │
           │                     │ Go to: ENV VARIABLE SETUP    │
           │                     └──────────────────────────────┘
           │
           └─ NO → "bash" is not recognized
                    ↓
               ┌──────────────────────────────────────┐
               │ INSTALL GIT FOR WINDOWS              │
               │                                      │
               │ 1. Visit:                            │
               │    https://git-scm.com/downloads/win │
               │ 2. Download installer                │
               │ 3. Run installer                     │
               │ 4. Complete installation             │
               └──────────────┬───────────────────────┘
                              │
                              ↓
               ┌──────────────────────────────────────┐
               │ After installation, go to:           │
               │ ENV VARIABLE SETUP                   │
               └──────────────────────────────────────┘
```

## Environment Variable Setup Decision Tree

```
┌────────────────────────────────────────┐
│ ENV VARIABLE SETUP                     │
│                                        │
│ Choose your method:                    │
└──────┬─────────────────────────────────┘
       │
       ├─────────────────┬─────────────────┬──────────────────
       │                 │                 │
       ▼                 ▼                 ▼
┌─────────────┐   ┌─────────────┐   ┌──────────────┐
│ GUI METHOD  │   │ POWERSHELL  │   │ COMMAND      │
│ (Easiest)   │   │ METHOD      │   │ PROMPT       │
└──────┬──────┘   └──────┬──────┘   └──────┬───────┘
       │                 │                 │
       ▼                 ▼                 ▼
┌─────────────┐   ┌─────────────┐   ┌──────────────┐
│ 1. Win + X  │   │ Run:        │   │ Run:         │
│ 2. System   │   │             │   │              │
│ 3. Advanced │   │ [System...  │   │ setx ...     │
│ 4. Env Vars │   │ Variable]   │   │              │
└──────┬──────┘   └──────┬──────┘   └──────┬───────┘
       │                 │                 │
       └─────────────────┴─────────────────┘
                         │
                         ▼
       ┌──────────────────────────────────────┐
       │ Variable Name:                       │
       │ CLAUDE_CODE_GIT_BASH_PATH            │
       │                                      │
       │ Variable Value:                      │
       │ C:\Program Files\Git\bin\bash.exe    │
       └──────────────┬───────────────────────┘
                      │
                      ▼
       ┌──────────────────────────────────────┐
       │ Scope Decision:                      │
       │                                      │
       │ ┌────────────┐  ┌────────────┐      │
       │ │ USER       │  │ MACHINE    │      │
       │ │            │  │            │      │
       │ │ No admin   │  │ Needs      │      │
       │ │ needed     │  │ admin      │      │
       │ │            │  │            │      │
       │ │ Just for   │  │ All users  │      │
       │ │ you        │  │            │      │
       │ └────────────┘  └────────────┘      │
       └──────────────┬───────────────────────┘
                      │
                      ▼
       ┌──────────────────────────────────────┐
       │ 1. Close all terminals               │
       │ 2. Close Claude Code                 │
       │ 3. Reopen both                       │
       └──────────────┬───────────────────────┘
                      │
                      ▼
       ┌──────────────────────────────────────┐
       │ Go to: VERIFICATION                  │
       └──────────────────────────────────────┘
```

## Verification Flowchart

```
┌────────────────────────────────────────┐
│ VERIFICATION PROCESS                   │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│ Run verification script:               │
│                                        │
│ PowerShell:  .\verify-setup.ps1        │
│ CMD:         verify-setup.bat          │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│ Did all tests pass?                    │
└──────┬─────────────────────────────────┘
       │
       ├─ YES (All green ✓) → ┌──────────────────────┐
       │                       │ SUCCESS!             │
       │                       │ Ready to use         │
       │                       │ Claude Code          │
       │                       └──────────────────────┘
       │
       └─ NO (Red ✗ or Yellow ⚠)
           ↓
       ┌────────────────────────────────────────┐
       │ Check specific failures:               │
       └──────┬─────────────────────────────────┘
              │
              ├─ "Git-bash not found"
              │   ↓
              │   └─→ Install Git for Windows
              │
              ├─ "Env variable not set"
              │   ↓
              │   └─→ Set CLAUDE_CODE_GIT_BASH_PATH
              │
              ├─ "Path doesn't exist"
              │   ↓
              │   └─→ Check path for typos
              │       Find correct bash.exe location
              │
              ├─ "Bash won't execute"
              │   ↓
              │   └─→ Check permissions
              │       Check antivirus
              │       Reinstall Git
              │
              └─ "WSL conflict"
                  ↓
                  └─→ Point to git-bash, not WSL
                      Update environment variable
```

## Troubleshooting Decision Tree

```
┌────────────────────────────────────────┐
│ CLAUDE CODE STILL NOT WORKING?         │
└──────┬─────────────────────────────────┘
       │
       ▼
┌────────────────────────────────────────┐
│ What's the symptom?                    │
└──────┬─────────────────────────────────┘
       │
       ├─ "bash.exe not found"
       │   ↓
       │   ┌────────────────────────────────┐
       │   │ 1. Verify Git installed        │
       │   │ 2. Check path spelling         │
       │   │ 3. Verify file exists          │
       │   │    Test: dir "C:\Program       │
       │   │          Files\Git\bin\        │
       │   │          bash.exe"             │
       │   └────────────────────────────────┘
       │
       ├─ "Variable not recognized"
       │   ↓
       │   ┌────────────────────────────────┐
       │   │ 1. Check variable name         │
       │   │    Must be exactly:            │
       │   │    CLAUDE_CODE_GIT_BASH_PATH   │
       │   │ 2. Restart terminal            │
       │   │ 3. Restart Claude Code         │
       │   │ 4. Try log out/in              │
       │   └────────────────────────────────┘
       │
       ├─ "Access Denied"
       │   ↓
       │   ┌────────────────────────────────┐
       │   │ Choose one:                    │
       │   │ A. Run as Administrator        │
       │   │ B. Use User scope instead      │
       │   │    (no admin needed)           │
       │   └────────────────────────────────┘
       │
       ├─ "Still fails after everything"
       │   ↓
       │   ┌────────────────────────────────┐
       │   │ 1. Run diagnostic:             │
       │   │    .\verify-setup.ps1          │
       │   │ 2. Check TROUBLESHOOTING.md    │
       │   │ 3. Verify Claude Code is       │
       │   │    completely closed           │
       │   │    (check Task Manager)        │
       │   │ 4. Try reboot (last resort)    │
       │   └────────────────────────────────┘
       │
       └─ Other issues
           ↓
           See docs/TROUBLESHOOTING.md
```

## Quick Reference: Common Paths

```
┌─────────────────────────────────────────────────────────────┐
│ WHERE IS MY BASH.EXE?                                       │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│ Standard 64-bit:                                            │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ C:\Program Files\Git\bin\bash.exe                   │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
│ 32-bit or older:                                            │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ C:\Program Files (x86)\Git\bin\bash.exe             │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
│ User installation:                                          │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ C:\Users\<YourName>\AppData\Local\Programs\         │    │
│ │ Git\bin\bash.exe                                    │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
│ Scoop package manager:                                      │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ C:\Users\<YourName>\scoop\apps\git\current\         │    │
│ │ bin\bash.exe                                        │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
│ NOT THIS (WSL - Wrong!):                                    │
│ ┌─────────────────────────────────────────────────────┐    │
│ │ ❌ C:\Windows\System32\bash.exe                     │    │
│ └─────────────────────────────────────────────────────┘    │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Setup Time Estimate

```
┌────────────────────────────────────────┐
│ EXPECTED SETUP TIME                    │
├────────────────────────────────────────┤
│                                        │
│ If Git already installed:              │
│ └─ 2-5 minutes                         │
│                                        │
│ If need to install Git:                │
│ └─ 10-15 minutes                       │
│    (including download time)           │
│                                        │
│ If troubleshooting needed:             │
│ └─ 5-20 minutes                        │
│    (depending on issue)                │
│                                        │
└────────────────────────────────────────┘
```

## Visual Step Summary

```
┌─────────┐     ┌─────────┐     ┌─────────┐     ┌─────────┐
│ Step 1  │ --> │ Step 2  │ --> │ Step 3  │ --> │ Step 4  │
│         │     │         │     │         │     │         │
│ Install │     │   Set   │     │ Restart │     │ Verify  │
│   Git   │     │ Env Var │     │  Apps   │     │  Works  │
└─────────┘     └─────────┘     └─────────┘     └─────────┘
    │               │               │               │
    ▼               ▼               ▼               ▼
 5-10 min        2-3 min        30 sec          1 min
```

## Help Resources Map

```
┌──────────────────────────────────────────────────────────┐
│                    HELP RESOURCES                        │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  Need quick start?                                       │
│  └─→ docs/QUICK-START.md                                │
│                                                          │
│  Want full instructions?                                 │
│  └─→ README.md                                           │
│                                                          │
│  Having problems?                                        │
│  └─→ docs/TROUBLESHOOTING.md                            │
│                                                          │
│  Want step-by-step checklist?                           │
│  └─→ docs/SETUP-CHECKLIST.md                            │
│                                                          │
│  Need to verify setup?                                   │
│  └─→ verify-setup.ps1 or verify-setup.bat               │
│                                                          │
│  Visual guide?                                           │
│  └─→ docs/SETUP-FLOWCHART.md (you are here!)           │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

## Success Indicators

```
┌────────────────────────────────────────┐
│ HOW DO I KNOW IT'S WORKING?            │
├────────────────────────────────────────┤
│                                        │
│ ✓ bash --version shows version        │
│ ✓ $env:CLAUDE_CODE_GIT_BASH_PATH      │
│   shows correct path                   │
│ ✓ verify-setup script all green       │
│ ✓ Claude Code starts without errors   │
│ ✓ Can execute commands in Claude Code │
│                                        │
│ If all above = TRUE                    │
│    └─→ ✅ SUCCESS!                    │
│                                        │
└────────────────────────────────────────┘
```

---

**Visual Guide Version:** 1.0.0  
**Last Updated:** 2024

For more detailed information, refer to the other documentation files in this repository.
