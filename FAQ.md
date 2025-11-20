# Frequently Asked Questions (FAQ)

Common questions about setting up Claude Code with Git Bash on Windows.

## General Questions

### What is Git Bash?

Git Bash is a command-line interface (bash shell) that comes with Git for Windows. It provides a Unix-like terminal environment on Windows, which Claude Code uses to execute commands.

### Why does Claude Code need Git Bash?

Claude Code requires a bash shell to execute certain commands. While macOS and Linux have bash pre-installed, Windows needs Git Bash to provide this functionality.

### Do I need to know how to use Git Bash?

No, you don't need to know how to use Git Bash directly. Claude Code will use it automatically in the background once it's properly configured.

### Is this the same as WSL (Windows Subsystem for Linux)?

No, Git Bash and WSL are different. Claude Code specifically requires Git Bash, not WSL. Make sure you're pointing to the Git Bash executable, not the WSL bash at `C:\Windows\System32\bash.exe`.

---

## Installation Questions

### Where should I install Git for Windows?

The default installation location is recommended: `C:\Program Files\Git\`. This is where the installer will place it by default, and it's the most common location users expect.

### Do I need administrator rights to install Git for Windows?

- **System-wide installation** (Program Files): Yes, requires administrator rights
- **User-only installation** (AppData): No, can be installed without admin rights

For most users, the system-wide installation is recommended.

### What options should I select during Git installation?

The default options are generally fine. Key points:
- ✅ Keep "Git Bash Here" option selected
- ✅ Default editor choice doesn't matter for Claude Code
- ✅ PATH environment option: Any choice works
- ✅ Line ending conversions: Default is fine

### Can I use portable Git?

Yes, as long as bash.exe is accessible. Point `CLAUDE_CODE_GIT_BASH_PATH` to the bash.exe location in your portable Git installation.

---

## Configuration Questions

### Should I set the environment variable at User or System level?

**User level** (recommended for most users):
- Only affects your account
- Doesn't require administrator rights
- Easier to change later

**System level** (for all users on the computer):
- Affects all user accounts
- Requires administrator rights
- Useful for shared computers

### What exactly should the environment variable value be?

The full path to bash.exe, including the filename:

✅ Correct:
```
C:\Program Files\Git\bin\bash.exe
```

❌ Incorrect (missing filename):
```
C:\Program Files\Git\bin
C:\Program Files\Git\bin\
```

❌ Incorrect (wrong slash direction):
```
C:/Program Files/Git/bin/bash.exe
```

### Do I need quotes around the path?

When setting the environment variable: **No quotes needed**

When using the path in commands: **Quotes are optional but recommended if path contains spaces**

```powershell
# Setting - no quotes needed in the value
[System.Environment]::SetEnvironmentVariable(
    'CLAUDE_CODE_GIT_BASH_PATH',
    'C:\Program Files\Git\bin\bash.exe',
    [System.EnvironmentVariableTarget]::User
)

# Using - quotes help with spaces but & handles it
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

### Can I add Git to PATH instead of setting CLAUDE_CODE_GIT_BASH_PATH?

Yes, if Git's bin directory is in your PATH, Claude Code should be able to find bash automatically. However, setting `CLAUDE_CODE_GIT_BASH_PATH` explicitly is more reliable and is the recommended approach.

---

## Verification Questions

### How do I know if Git Bash is working correctly?

Run these tests:

```powershell
# Test 1: Check environment variable
$env:CLAUDE_CODE_GIT_BASH_PATH
# Should output path to bash.exe

# Test 2: Check version
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
# Should output: GNU bash, version X.X.X...

# Test 3: Test command execution
& $env:CLAUDE_CODE_GIT_BASH_PATH -c "echo 'Hello'"
# Should output: Hello
```

Or simply run:
```powershell
.\validate-setup.ps1
```

### Why does the environment variable show in System Properties but not in my terminal?

You need to restart your terminal after setting an environment variable. The terminal only reads environment variables when it starts.

1. Close the terminal completely
2. Open a new terminal window
3. Check again: `$env:CLAUDE_CODE_GIT_BASH_PATH`

### The validation script passes but Claude Code still doesn't work. Why?

Try these steps in order:

1. **Restart your IDE/editor completely** (not just reload window)
2. **Restart Windows** - Sometimes required for all applications to pick up changes
3. **Update Claude Code** - Ensure you're using the latest version
4. **Check Claude Code logs** - Look for specific error messages

---

## Troubleshooting Questions

### I have multiple versions of Git installed. Which should I use?

Use the one in `C:\Program Files\Git\bin\bash.exe` if available. This is typically the most recent system-wide installation.

If you have multiple installations:
1. Check version numbers: `& "path\to\bash.exe" --version`
2. Use the most recent version
3. Consider uninstalling older versions to avoid confusion

### What if bash.exe is not in any of the common locations?

Search for it:

```powershell
# Search entire C: drive (may take a while)
Get-ChildItem -Path "C:\" -Filter "bash.exe" -Recurse -ErrorAction SilentlyContinue | 
    Where-Object { $_.FullName -like "*Git*" } |
    Select-Object FullName
```

Or use Windows Search:
1. Press Win+S
2. Search for "bash.exe"
3. Look for one in a Git directory

### Can I use a different bash (like Cygwin)?

While technically you could point to other bash implementations, Git Bash is the officially supported and recommended option for Claude Code on Windows. Other bash implementations may not work correctly.

### I'm getting "access denied" errors. What should I do?

1. **Run PowerShell as Administrator:**
   - Right-click PowerShell
   - Select "Run as Administrator"
   - Try setup again

2. **Check antivirus software:**
   - Some antivirus programs block script execution
   - Add exception for PowerShell scripts if needed

3. **Check execution policy:**
   ```powershell
   Get-ExecutionPolicy
   # If restricted, set to RemoteSigned:
   Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Why do I need to restart Windows?

Environment variable changes are read by processes when they start. Some applications (especially IDEs) may cache environment variables or have child processes that don't pick up changes until the parent is fully restarted. A Windows restart ensures all processes get the updated environment.

---

## Advanced Questions

### Can I set this temporarily for testing?

Yes, set it only for the current PowerShell session:

```powershell
$env:CLAUDE_CODE_GIT_BASH_PATH = "C:\Program Files\Git\bin\bash.exe"
```

This only lasts until you close the terminal window.

### Can I set different bash paths for different projects?

The `CLAUDE_CODE_GIT_BASH_PATH` is a system-wide or user-wide setting. However, you could:
1. Use temporary environment variables in specific terminals
2. Create batch scripts that set the variable before launching Claude Code
3. Use different user accounts with different configurations

### What if I'm using a corporate/managed computer?

You may need to:
1. Contact IT to install Git for Windows
2. Request administrator rights to set environment variables
3. Use user-level environment variables if system-level is blocked
4. Consider portable Git installation in your user directory

### Can I automate this setup for multiple computers?

Yes, create a PowerShell script:

```powershell
# setup-all.ps1
# Download and run on each computer

# Find bash.exe
$bashPath = "C:\Program Files\Git\bin\bash.exe"

if (-not (Test-Path $bashPath)) {
    Write-Host "Git not found. Please install Git for Windows first."
    exit 1
}

# Set environment variable
[System.Environment]::SetEnvironmentVariable(
    'CLAUDE_CODE_GIT_BASH_PATH',
    $bashPath,
    [System.EnvironmentVariableTarget]::User
)

Write-Host "Setup complete!"
```

### Does this work on Windows Server?

Yes, the same process works on Windows Server. Install Git for Windows and set the environment variable following the same steps.

### Can I use this with Windows Terminal?

Yes, Windows Terminal is just a terminal emulator. The setup works the same whether you're using:
- Windows Terminal
- PowerShell
- Command Prompt
- Any other terminal emulator

Just remember to restart the terminal after setting environment variables.

---

## Script Questions

### Do I need to run the scripts as Administrator?

- **quick-setup.ps1**: Only if you want system-wide configuration
- **validate-setup.ps1**: No, runs fine as regular user
- Setting user-level variables: No
- Setting system-level variables: Yes

### What does the validation script check?

The validation script checks:
1. ✅ Git for Windows installation
2. ✅ bash.exe exists in common locations
3. ✅ Environment variable is set
4. ✅ Path is valid and points to bash.exe
5. ✅ bash.exe can be executed
6. ✅ Bash can run commands
7. ✅ No common conflicts (WSL, PATH issues)

### Can I modify the scripts?

Yes, all scripts are provided as-is and can be modified to suit your needs. They're standard PowerShell scripts with clear comments.

### The scripts won't run. What's wrong?

Likely an execution policy restriction:

```powershell
# Check current policy
Get-ExecutionPolicy

# Allow scripts to run
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser

# Then try again
.\validate-setup.ps1
```

---

## Error Message Questions

### "The term 'bash' is not recognized..."

This means:
1. Git Bash is not installed, OR
2. bash.exe is not in your PATH, OR  
3. You haven't set the CLAUDE_CODE_GIT_BASH_PATH variable

Solution: Run `.\quick-setup.ps1`

### "The system cannot find the path specified"

The path in CLAUDE_CODE_GIT_BASH_PATH is incorrect.

1. Find correct bash.exe location
2. Update the environment variable
3. Restart terminal

### "File name, directory name, or volume label syntax is incorrect"

There's a problem with the path format:
- Check for typos
- Use backslashes `\`, not forward slashes `/`
- Ensure path ends with `bash.exe`
- Remove any extra quotes or spaces

---

## Performance Questions

### Does this slow down my system?

No, having Git Bash installed and the environment variable set has no performance impact. Git Bash only runs when Claude Code invokes it.

### How much disk space does Git for Windows need?

Git for Windows requires approximately 300-500 MB of disk space.

---

## Update and Maintenance Questions

### What happens if I update Git for Windows?

If Git is installed to the same location, everything continues to work. If it installs to a new location, you'll need to update the CLAUDE_CODE_GIT_BASH_PATH variable.

### Do I need to reconfigure after Windows updates?

Usually no. Environment variables persist through Windows updates. However, if you encounter issues after an update, run the validation script to verify.

### How do I uninstall Git Bash if I no longer need it?

1. Uninstall Git for Windows:
   - Control Panel → Programs → Uninstall Git
2. Remove environment variable:
   ```powershell
   [System.Environment]::SetEnvironmentVariable(
       'CLAUDE_CODE_GIT_BASH_PATH',
       $null,
       [System.EnvironmentVariableTarget]::User
   )
   ```

---

## Still Have Questions?

1. **Check the detailed setup guide:** [WINDOWS_SETUP.md](WINDOWS_SETUP.md)
2. **Review troubleshooting:** [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
3. **Run the validation script:** `.\validate-setup.ps1`
4. **Check the setup checklist:** [CHECKLIST.md](CHECKLIST.md)

---

## Quick Reference

### Most Common Issues

1. **Forgot to restart terminal** → Close and reopen
2. **Wrong bash.exe path** → Use `C:\Program Files\Git\bin\bash.exe`
3. **Git not installed** → Install from https://git-scm.com/downloads/win
4. **Using WSL bash** → Point to Git bash instead
5. **IDE not restarted** → Completely close and reopen IDE

### Quick Setup Command

```powershell
# All-in-one setup
.\quick-setup.ps1

# Then validate
.\validate-setup.ps1
```

### Quick Verification

```powershell
# Check and test
$env:CLAUDE_CODE_GIT_BASH_PATH
& $env:CLAUDE_CODE_GIT_BASH_PATH --version
```

### Quick Fix

```powershell
# If something's wrong, reset everything
[System.Environment]::SetEnvironmentVariable(
    'CLAUDE_CODE_GIT_BASH_PATH',
    'C:\Program Files\Git\bin\bash.exe',
    [System.EnvironmentVariableTarget]::User
)
# Then restart terminal
```
