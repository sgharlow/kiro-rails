# Kiro Rails - Practical Usage Guide

## Real-World Scenarios

### Scenario 1: Starting a New Feature

**Situation:** You need to add user authentication to your app.

```bash
# 1. Initialize Kiro Rails
bash kiro-rails/scripts/init.sh

# 2. Start conversation with Kiro
```

**You:** "I need to add user authentication with JWT tokens. I'm using Kiro Rails - please read KIRO.md first."

**Kiro:** *Reads KIRO.md* "I'll help you add JWT authentication following Kiro Rails constraints. Let me start by connecting to a real auth service within 30 minutes..."

```bash
# 3. After 25 minutes, check compliance
bash kiro-rails/scripts/verify.sh

# Output shows:
# Session time: 25 minutes
# ⚠ Mocks allowed for 5 more minutes
```

**Kiro:** "I've set up the auth endpoints. Let me now connect to the real database instead of using mocks..."

```bash
# 4. Capture evidence of working auth
bash kiro-rails/scripts/capture-evidence.sh api "JWT login endpoint working"

# 5. Check deployment readiness
bash kiro-rails/scripts/check-drs.sh
# Score: 75/100 - Almost there
```

### Scenario 2: Fixing Production Bug

**Situation:** Users report login is broken in production.

```bash
# 1. Check current state
bash kiro-rails/scripts/check-drs.sh
# Score: 82/100

# 2. Verify scope before starting
git status
# 2 files already modified
```

**You:** "Login is failing for users. Fix this bug - remember Kiro Rails limits (3 files left to modify)."

**Kiro:** "I'll fix the login bug within scope limits. Current status: 2 files modified, 3 remaining..."

*Kiro fixes the bug in 2 files*

```bash
# 3. Verify the fix
npm test  # or your test command

# 4. Capture evidence
bash kiro-rails/scripts/capture-evidence.sh test "Login bug fixed - tests passing"
bash kiro-rails/scripts/capture-evidence.sh api "Login endpoint responding correctly"

# 5. Final check
bash kiro-rails/scripts/ready-to-deploy.sh
# ✅ READY TO DEPLOY
```

### Scenario 3: Adding Database Migration

**Situation:** Need to add a new table and migrate existing data.

**You:** "Add a user_preferences table with migration. Using Kiro Rails."

**Timeline with Kiro Rails:**

```bash
# Minute 0-15: Kiro creates migration
# Minute 15: Check progress
bash kiro-rails/scripts/verify.sh
# ⚠ Mocks allowed for 15 more minutes

# Minute 20: Kiro connects to real database
# Minute 25: Evidence capture
bash kiro-rails/scripts/capture-evidence.sh db "Migration tested on real database"

# Minute 30: Mock timeout enforced
bash kiro-rails/scripts/verify.sh
# ✓ No mocks present (required after 30min)

# Minute 45: Feature complete
bash kiro-rails/scripts/check-drs.sh
# Score: 88/100 - READY TO DEPLOY! 🚀
```

## Common Workflows

### Daily Development Flow

```bash
# Morning: Start work
bash kiro-rails/scripts/init.sh
"Kiro, continuing work on [feature]. Kiro Rails active."

# Every 30 minutes
bash kiro-rails/scripts/verify.sh  # Quick compliance check
bash kiro-rails/scripts/capture-evidence.sh [type] "[what's working]"

# Before lunch
bash kiro-rails/scripts/check-drs.sh  # See overall progress

# End of day
bash kiro-rails/scripts/ready-to-deploy.sh  # Final check
git commit -m "Feature complete, DRS: 87"
```

### Emergency Debugging

```bash
# When things go wrong
bash kiro-rails/scripts/diagnose.sh

# Output:
# Checking for mocks... Found 3 instances
#   Fix: Replace with real service calls
# Checking scope... 8 files changed (limit: 5)
#   Fix: git checkout unnecessary files
```

**Quick fixes based on diagnosis:**
```bash
# Too many files changed
git status  # See all changes
git checkout file6.js file7.js file8.js  # Revert extras

# Mocks still present
grep -r "mock" --include="*.js" .  # Find them
# Then ask Kiro: "Replace these 3 mocks with real calls"
```

### Preparing for Code Review

```bash
# 1. Full compliance check
bash kiro-rails/scripts/verify.sh

# 2. DRS assessment
bash kiro-rails/scripts/check-drs.sh

# 3. Deployment readiness
bash kiro-rails/scripts/ready-to-deploy.sh

# 4. Generate evidence summary
ls -la evidence/  # Show all captured proofs
```

**In your PR description:**
```markdown
## Changes
- Added user authentication feature
- Fixed login timeout bug

## Kiro Rails Compliance
- DRS Score: 87/100 ✅
- Scope: 4 files, 180 lines ✅
- Real services: Connected ✅
- Tests: All passing ✅
- Evidence: 6 captures in /evidence ✅

Ready for review and deployment.
```

## AWS Kiro Interaction Patterns

### Pattern 1: Enforcement Reminder
When Kiro suggests something that violates rules:

**Kiro:** "Let me create a mock service for testing..."

**You:** "Check KIRO.md - we're at 35 minutes, need real services now."

**Kiro:** "You're right, I need to use real services after 30 minutes. Let me connect to the actual API instead..."

### Pattern 2: Scope Control
When changes are getting too large:

**You:** "Also add user profiles, settings, and preferences."

**Kiro:** "Checking Kiro Rails limits... We've already modified 4 files. Adding all these features would exceed the 5-file limit. Let's complete user profiles first (1 file remaining), then start a new session for settings and preferences."

### Pattern 3: Evidence-Driven Development
Kiro working with evidence requirements:

**Kiro:** "I've implemented the payment processing. Let me help you capture evidence:"

```bash
# Kiro suggests:
bash kiro-rails/scripts/capture-evidence.sh api "Payment endpoint processes transactions"
bash kiro-rails/scripts/capture-evidence.sh test "Payment validation tests passing"
```

## Time Management

### 30-Minute Checkpoint
```bash
bash kiro-rails/scripts/verify.sh
# If mocks present: "Kiro, 30 minutes up - replace mocks with real services"
```

### 60-Minute Checkpoint
```bash
bash kiro-rails/scripts/check-drs.sh
# If score < 40: "We need at least one working feature by 60 minutes"
```

### 90-Minute Checkpoint
```bash
bash kiro-rails/scripts/verify.sh
# Check: Error handling should be complete
# If not: "Add try/catch blocks for all API calls"
```

### 120-Minute Checkpoint
```bash
bash kiro-rails/scripts/ready-to-deploy.sh
# Should show: ✅ READY TO DEPLOY
# If not: Use diagnose.sh to identify blockers
```

## Troubleshooting Common Issues

### Issue: "Kiro ignores the rules"

**Solution:**
```
STOP. You must follow Kiro Rails rules in KIRO.md.
Current violations:
- 7 files changed (limit: 5)
- Mocks present after 30 minutes
Please fix these before continuing.
```

### Issue: "DRS score stuck at 60"

**Solution:**
```bash
bash kiro-rails/scripts/diagnose.sh
# Follow the "Quick wins" suggestions

# Then tell Kiro:
"Our DRS is 60. Priority fixes from diagnose.sh:
1. Remove remaining mocks (+25 points)
2. Add error handling (+15 points)
Please fix these to get us to 85+."
```

### Issue: "Too many TODOs accumulating"

**Solution:**
```
Kiro, we have 8 TODOs in the code. Kiro Rails penalizes TODOs.
Either:
1. Complete them now, or
2. Remove them if not critical
We need clean code for deployment.
```

## Best Practices

### DO:
- ✅ Run `verify.sh` every 30 minutes
- ✅ Capture evidence immediately when something works
- ✅ Check DRS before asking Kiro to add more features
- ✅ Use `diagnose.sh` when stuck
- ✅ Mention Kiro Rails in every conversation start

### DON'T:
- ❌ Skip evidence capture ("I'll do it later")
- ❌ Ignore time gates
- ❌ Let mocks persist past 30 minutes
- ❌ Exceed scope limits "just this once"
- ❌ Deploy with DRS < 85

## Advanced Usage

### Custom Evidence Types
```bash
# Create custom evidence for specific needs
echo '{"type":"security","scan":"passed","timestamp":"'$(date -Iseconds)'"}' > evidence/security-$(date +%s).json
```

### Continuous Integration
```yaml
# .github/workflows/claude-rails.yml
name: Kiro Rails Check
on: [push]
jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - run: bash kiro-rails/scripts/verify.sh
      - run: bash kiro-rails/scripts/check-drs.sh
```

### Team Coordination
```bash
# Share session state with team
cat .kiro-rails/session.json
# Shows when session started, current gate, mock timeout

# Share evidence
tar -czf evidence-$(date +%Y%m%d).tar.gz evidence/
# Send to team for review
```

## Quick Reference Card

```bash
# Essential commands in order of frequency
bash kiro-rails/scripts/verify.sh          # Every 30 min
bash kiro-rails/scripts/capture-evidence.sh # When something works
bash kiro-rails/scripts/check-drs.sh       # Check score
bash kiro-rails/scripts/diagnose.sh        # When stuck
bash kiro-rails/scripts/ready-to-deploy.sh # Final check

# Tell Kiro
"Using Kiro Rails - read KIRO.md"          # Start of conversation
"Check time gate - we're at X minutes"       # Enforce gates
"DRS check shows X/100 - fix priority items" # Drive improvements
"Scope limit: X files remaining"             # Prevent overflow
```

---

**Remember:** Kiro Rails is your co-pilot, not your autopilot. Guide Kiro with the framework, and you'll ship better code faster!