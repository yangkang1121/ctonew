# Contributing to Claude Code Windows Git-Bash Setup Guide

Thank you for your interest in improving this documentation! This guide helps Windows users configure Claude Code with git-bash, and community contributions make it better for everyone.

## How to Contribute

### Reporting Issues

If you encounter problems with the setup process or find errors in the documentation:

1. **Check existing documentation first:**
   - Review [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)
   - Check [FAQ.md](docs/FAQ.md)
   - Run `verify-setup.ps1` for diagnostics

2. **Report the issue:**
   - Describe what you were trying to do
   - Include error messages or unexpected behavior
   - Mention your Windows version
   - Include output from verification script if relevant
   - Note which documentation you followed

### Suggesting Improvements

We welcome suggestions for:
- Clearer explanations
- Additional troubleshooting scenarios
- Better code examples
- New FAQ entries
- Improved scripts
- Additional diagrams or visuals

### Contributing Documentation

#### Documentation Standards

- **Clear and concise:** Use simple language suitable for beginners
- **Tested:** Verify all commands and instructions work on Windows 10/11
- **Complete:** Include context and explanation, not just commands
- **Well-formatted:** Follow existing markdown style
- **Accessible:** Consider users with varying technical skill levels

#### What to Document

**High Priority:**
- Solutions to common problems not yet covered
- Alternative installation methods
- New troubleshooting scenarios
- Improved error message explanations

**Welcome Additions:**
- Corporate/enterprise environment considerations
- Automation scripts for IT administrators
- Integration with other tools
- Performance tips
- Security best practices

#### Documentation Structure

When adding content:

- **README.md** - Core setup instructions (keep beginner-friendly)
- **QUICK-START.md** - Only essential commands (keep brief)
- **TROUBLESHOOTING.md** - Detailed problem solutions
- **FAQ.md** - Q&A format for common questions
- **SETUP-CHECKLIST.md** - Checkbox format instructions
- **SETUP-FLOWCHART.md** - Visual decision trees

### Contributing Code (Scripts)

#### Script Guidelines

**PowerShell Scripts:**
- Use PowerShell 5.1+ compatible syntax (built into Windows)
- Include error handling with `try/catch`
- Provide clear, color-coded output
- Test on both Windows 10 and 11
- Comment complex logic

**Batch Scripts:**
- Maintain compatibility with cmd.exe
- Handle spaces in paths correctly
- Provide clear output messages
- Test thoroughly

**Script Standards:**
- Return appropriate exit codes (0 = success, 1 = failure)
- Don't require admin rights unless necessary
- Fail gracefully with helpful error messages
- Include usage instructions in comments

### Testing Guidelines

Before submitting changes:

1. **Test on Windows 10 and 11** if possible
2. **Verify all commands** in fresh Command Prompt and PowerShell sessions
3. **Check paths** with spaces work correctly
4. **Test both User and Machine scope** environment variables
5. **Run verification scripts** to ensure they still work
6. **Proofread** for typos and grammar

### Code of Conduct

- **Be respectful:** Treat all contributors with respect
- **Be constructive:** Provide helpful, actionable feedback
- **Be patient:** Remember that contributors have varying skill levels
- **Be inclusive:** Welcome contributions from everyone

## Pull Request Process

1. **Fork the repository**
2. **Create a feature branch:** `git checkout -b feature/your-feature-name`
3. **Make your changes:**
   - Update relevant documentation
   - Test thoroughly
   - Update DOCUMENTATION-INDEX.md if adding new files
4. **Commit with clear messages:**
   - `git commit -m "Add troubleshooting for X"`
   - `git commit -m "Fix typo in README"`
   - `git commit -m "Improve PowerShell script error handling"`
5. **Push to your fork:** `git push origin feature/your-feature-name`
6. **Create a Pull Request** with:
   - Clear description of changes
   - Reason for changes
   - Testing performed
   - Any related issues

## Review Process

- Submissions will be reviewed for accuracy and clarity
- May request changes or improvements
- Approved changes will be merged and credited

## Recognition

All contributors will be recognized! We appreciate:
- Bug reports
- Documentation improvements
- Code contributions
- Testing and feedback
- Spreading the word

## Questions?

Not sure if your contribution fits? Open an issue to discuss:
- Large changes or restructuring
- New script additions
- Significant documentation changes
- Translation efforts

## Style Guide

### Markdown Style

**Headers:**
```markdown
# Main Title (H1 - once per document)
## Section (H2)
### Subsection (H3)
```

**Code Blocks:**
- Use language-specific code blocks
- Include comments for clarity
- Show expected output when helpful

**PowerShell:**
```powershell
# Comment explaining what this does
[System.Environment]::SetEnvironmentVariable('VAR_NAME', 'value', 'User')
```

**Batch:**
```cmd
rem Comment explaining what this does
setx VAR_NAME "value"
```

**Command output:**
```
C:\> bash --version
GNU bash, version 5.2.15(1)-release (x86_64-pc-msys)
```

**Lists:**
- Use `-` for unordered lists
- Use `1.` for ordered lists
- Indent sub-items with 2 spaces

**Emphasis:**
- Use **bold** for important terms
- Use *italics* for emphasis
- Use `code` for commands, paths, and variables

**Links:**
- Use descriptive link text: `[README.md](README.md)`
- Not: `click [here](link)`

### Writing Style

**Voice:**
- Use second person ("you") for instructions
- Use active voice when possible
- Be direct and clear

**Technical Terms:**
- Define terms the first time used
- Link to relevant documentation
- Consider different experience levels

**Instructions:**
- Number sequential steps
- Use checkboxes for checklists
- Include expected outcomes

**Examples:**
✅ Good:
```markdown
1. Open PowerShell
2. Run the following command:
   ```powershell
   bash --version
   ```
3. You should see output showing the bash version
```

❌ Avoid:
```markdown
Just run bash --version to check the version.
```

## Common Contribution Areas

### High-Impact Contributions

1. **New Troubleshooting Scenarios:**
   - Document problems you encountered
   - Include solution that worked for you
   - Add to TROUBLESHOOTING.md

2. **FAQ Additions:**
   - Questions you had during setup
   - Common misconceptions
   - Add to FAQ.md

3. **Script Improvements:**
   - Better error detection
   - More helpful output
   - Additional checks

4. **Clarifications:**
   - Confusing instructions made clearer
   - Additional context
   - Better examples

### Easy First Contributions

- Fix typos
- Improve formatting
- Add missing links
- Clarify confusing sentences
- Add examples
- Update outdated information

## Development Setup

To work on this documentation locally:

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd <repository-name>
   ```

2. **Create a branch:**
   ```bash
   git checkout -b feature/your-feature
   ```

3. **Edit documentation:**
   - Use any text editor
   - Preview Markdown locally
   - Test scripts on Windows

4. **Test scripts:**
   ```powershell
   .\verify-setup.ps1
   ```
   ```cmd
   verify-setup.bat
   ```

5. **Verify links:**
   - Check all internal links work
   - Verify external links are accessible

6. **Commit and push:**
   ```bash
   git add .
   git commit -m "Your clear commit message"
   git push origin feature/your-feature
   ```

## License

By contributing, you agree that your contributions will be licensed under the same MIT License that covers this project.

## Thank You!

Every contribution, no matter how small, helps make this guide better for the community. We appreciate your time and effort! 🎉

---

**Questions about contributing?**
Open an issue labeled "question" and we'll be happy to help!
