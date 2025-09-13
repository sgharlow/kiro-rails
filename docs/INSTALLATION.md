# Kiro Rails - Installation Guide

## Prerequisites

- **Bash shell** (Linux, Mac, WSL, or Git Bash on Windows)
- **Git** (recommended for scope tracking)
- **AWS Kiro** or any Kiro-powered coding assistant

## Installation Methods

### Method 1: Direct Copy (Simplest)

1. **Download Kiro Rails**
   ```bash
   # From your project root
   git clone https://github.com/yourusername/kiro-rails.git kiro-rails-temp
   mv kiro-rails-temp/kiro-rails ./kiro-rails
   rm -rf kiro-rails-temp
   ```

2. **Make Scripts Executable**
   ```bash
   chmod +x kiro-rails/scripts/*.sh
   ```

3. **Initialize Your Project**
   ```bash
   bash kiro-rails/scripts/init.sh
   ```

### Method 2: Git Submodule

1. **Add as Submodule**
   ```bash
   git submodule add https://github.com/yourusername/kiro-rails.git kiro-rails
   ```

2. **Initialize**
   ```bash
   chmod +x kiro-rails/scripts/*.sh
   bash kiro-rails/scripts/init.sh
   ```

### Method 3: Manual Installation

1. **Create Directory Structure**
   ```bash
   mkdir -p kiro-rails/scripts
   mkdir -p kiro-rails/docs
   mkdir -p kiro-rails/templates
   ```

2. **Copy Files**
   - Copy all `.sh` files to `kiro-rails/scripts/`
   - Copy `KIRO.md` to `kiro-rails/`
   - Copy documentation to `kiro-rails/docs/`

3. **Make Executable and Initialize**
   ```bash
   chmod +x kiro-rails/scripts/*.sh
   bash kiro-rails/scripts/init.sh
   ```

## Platform-Specific Instructions

### macOS / Linux

No additional setup needed. Scripts work out of the box.

### Windows

#### Option 1: Git Bash (Recommended)
1. Install Git for Windows (includes Git Bash)
2. Run all commands in Git Bash terminal
3. Scripts work without modification

#### Option 2: WSL (Windows Subsystem for Linux)
1. Install WSL2
2. Use Ubuntu or preferred Linux distribution
3. Run commands in WSL terminal

#### Option 3: PowerShell (Adaptation Required)
1. Convert bash scripts to PowerShell
2. Basic PowerShell versions:

```powershell
# check-drs.ps1 (simplified PowerShell version)
Write-Host "Kiro Rails - DRS Calculator" -ForegroundColor Blue
$score = 0

# Check for real services
if (Select-String -Path *.js,*.py,*.ts -Pattern "https://" -ErrorAction SilentlyContinue) {
    Write-Host "✓ Real services found" -ForegroundColor Green
    $score += 25
}

# Check for tests
if (Test-Path package.json) {
    npm test 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Tests passing" -ForegroundColor Green
        $score += 20
    }
}

Write-Host "DRS Score: $score/100"
```

## Configuration

### Setting Up KIRO.md

After installation, `KIRO.md` is copied to your project root. This file tells AWS Kiro the rules to follow.

**Default Configuration:**
- 30-minute mock timeout
- 5 file change limit
- 200 line addition limit
- DRS ≥ 85 for deployment

**To Customize:**
Edit `KIRO.md` after initialization:

```markdown
# Example: Stricter limits for critical projects
### 2. Scope Limits (Per Session)
- Maximum 3 files changed  # Reduced from 5
- Maximum 100 lines added   # Reduced from 200
```

### Integrating with AWS Kiro

1. **First Time Setup**
   When starting a new conversation with AWS Kiro:
   ```
   I'm using Kiro Rails. Please read KIRO.md first, then help me [your task].
   ```

2. **Returning to Work**
   ```
   Continuing work on [project]. Kiro Rails is active (see KIRO.md).
   Check current DRS: bash kiro-rails/scripts/check-drs.sh
   ```

3. **AWS Kiro Will Automatically:**
   - Read and follow KIRO.md rules
   - Respect time gates and limits
   - Ask for evidence captures when needed
   - Check DRS before suggesting deployment

## Verification

After installation, verify everything works:

```bash
# 1. Check installation
ls -la kiro-rails/scripts/
# Should show all .sh scripts

# 2. Test initialization
bash kiro-rails/scripts/init.sh
# Should create evidence/ and .kiro-rails/ directories

# 3. Test DRS calculation
bash kiro-rails/scripts/check-drs.sh
# Should show score (might be 0 initially)

# 4. Test verification
bash kiro-rails/scripts/verify.sh
# Should show compliance status

# 5. Check KIRO.md
cat KIRO.md
# Should show Kiro Rails rules
```

## Project Structure After Installation

```
your-project/
├── KIRO.md                  # Rules for Kiro (from template)
├── kiro-rails/              # Framework directory
│   ├── KIRO.md              # Template/reference
│   ├── README.md            # Framework documentation
│   ├── scripts/             # All bash scripts
│   │   ├── init.sh
│   │   ├── check-drs.sh
│   │   ├── verify.sh
│   │   ├── capture-evidence.sh
│   │   ├── ready-to-deploy.sh
│   │   └── diagnose.sh
│   └── docs/                # Additional documentation
├── evidence/                # Proof captures (created by init.sh)
│   └── init-[timestamp].json
└── .kiro-rails/             # Session tracking (created by init.sh)
    └── session.json
```

## Updating Kiro Rails

To update to a newer version:

```bash
# 1. Backup your customizations
cp KIRO.md KIRO.md.backup

# 2. Update the framework
cd kiro-rails
git pull  # If using git
# Or re-download and replace files

# 3. Re-apply customizations
# Review KIRO.md and merge your customizations back
```

## Uninstalling

To remove Kiro Rails:

```bash
# Remove framework (keeps your evidence)
rm -rf kiro-rails
rm KIRO.md

# Full removal (including evidence)
rm -rf kiro-rails evidence .kiro-rails KIRO.md
```

## Troubleshooting Installation

### Permission Denied
```bash
# Fix: Make scripts executable
chmod +x kiro-rails/scripts/*.sh
```

### Scripts Not Found
```bash
# Fix: Use correct path
bash ./kiro-rails/scripts/init.sh  # Note the ./
```

### Line Ending Issues (Windows)
```bash
# Fix: Convert line endings
dos2unix kiro-rails/scripts/*.sh
# Or in Git:
git config core.autocrlf true
```

### Git Not Available
Kiro Rails works without git but with limited scope tracking. Install git for full functionality:
- Mac: `brew install git`
- Linux: `apt-get install git` or `yum install git`
- Windows: Download from git-scm.com

## Next Steps

After installation:
1. Read [USAGE.md](USAGE.md) for practical examples
2. Review [BENEFITS.md](BENEFITS.md) to understand the value
3. Start using with: `bash kiro-rails/scripts/init.sh`

---

**Need help?** The simplest installation is just copying the files and running init.sh!