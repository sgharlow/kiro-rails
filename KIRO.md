# Kiro Rails - Development Framework
**Lightweight guardrails for superior AI-assisted development**
**Enhanced with Kiro's Specification-Driven Development**

## Specification-Driven Development (Kiro Native)

### Kiro Project Structure
Kiro stores specifications in `.kiro/specs/PROJECT_NAME/`:
1. **requirements.md** - WHAT to build (scope control)
2. **design.md** - HOW to build it (architecture & contracts)
3. **tasks.md** - STEPS to completion (progress tracking)

**Multiple Projects:** Kiro supports multiple project specs in one repository.
**Active Project:** Set with `echo 'PROJECT_NAME' > .kiro-active`

**IMPORTANT:** All changes MUST align with these specifications. Run `bash kiro-rails/scripts/check-specification.sh` to verify.

## Core Rules (Check Every 30 Minutes)

### 1. Real Services Only (After 30 Minutes)
- First 30 minutes: Mocks allowed for setup
- After 30 minutes: MUST connect to real services
- Capture evidence: API responses, database queries

### 2. Scope Limits (Per Session)
- Maximum 5 files changed
- Maximum 200 lines added
- Focus on ONE feature at a time

### 3. Progress Gates
| Time | Required State | Evidence |
|------|---------------|----------|
| 30min | Real connection established | API response captured |
| 60min | Core feature working | One test passing |
| 90min | Error handling complete | Failures handled gracefully |
| 120min | Ready to ship | DRS ≥ 85 |

### 4. DRS Score (Deployability Rating)
Run `bash kiro-rails/scripts/check-drs.sh` to get your score:

### 5. Specification Compliance (Kiro-Specific)
Run `bash kiro-rails/scripts/check-specification.sh` to verify:
- Requirements alignment
- Design conformance
- Task completion
- Contract integrity
- **85+** Ready to deploy
- **70-84** Close, address gaps
- **Below 70** Major issues to fix

## Session Commands

### Starting Work
```bash
# First time on project
bash kiro-rails/scripts/init.sh

# Review specifications (detects active project automatically)
bash kiro-rails/scripts/detect-kiro-project.sh
# Or manually check:
cat .kiro/specs/*/requirements.md

# Returning to work
bash kiro-rails/scripts/check-drs.sh
bash kiro-rails/scripts/check-specification.sh
```

### Every 30 Minutes
```bash
# Quick compliance check
bash kiro-rails/scripts/verify.sh

# Capture evidence
bash kiro-rails/scripts/capture-evidence.sh [type] [description]
```

### Before Deployment
```bash
# Full deployment readiness check
bash kiro-rails/scripts/ready-to-deploy.sh
```

## Architecture Preservation

### Follow the Specification
1. **requirements.md is law** - Don't add features not listed
2. **design.md is the blueprint** - Don't change architecture
3. **tasks.md is the roadmap** - Complete tasks in order

### NEVER Break What's Working
1. **Respect Existing Interfaces** - Do not change function signatures, API contracts, or data schemas without explicit approval
2. **Document Contract Changes** - Any interface modification MUST be logged in `evidence/contract-changes.log` with:
   - What changed (before/after)
   - Why it was necessary
   - What consumers were affected
   - How backward compatibility is maintained
3. **Run Integration Tests** - Before modifying any shared interface:
   ```bash
   # Check for contract violations
   bash kiro-rails/scripts/check-contracts.sh

   # Run integration tests if available
   npm run test:integration || make test-integration
   ```
4. **Confidence Declarations** - Include confidence level in commit messages:
   - `CONFIDENCE: HIGH` - Certain this won't break anything
   - `CONFIDENCE: MEDIUM` - Should work but needs verification
   - `CONFIDENCE: LOW` - Risky change, extensive testing needed

## Working with AWS Kiro

### Specification-First Workflow
1. **Read specifications first** - requirements.md, design.md, tasks.md
2. **Validate changes** - Run check-specification.sh regularly
3. **Update tasks.md** - Mark completed items with [x]

### Use Built-in Features
1. **Task Management** - Track your tasks systematically
2. **File References** - Use `file:line` format (e.g., `src/app.js:42`)
3. **Parallel Execution** - Run multiple checks simultaneously

### Best Practices
1. **Declare Confidence** - State HIGH/MEDIUM/LOW with each major decision
2. **Document Blockers** - If stuck, document what's blocking and why
3. **Test Incrementally** - One working feature > many broken features
4. **Evidence Everything** - Screenshot, log, or capture proof of functionality

## Quick Patterns

### Pattern: Real Service First
```javascript
// BAD: Starting with mock
const users = [{id: 1, name: "Test"}];

// GOOD: Connect immediately
const response = await fetch('https://api.example.com/users');
const users = await response.json();
```

### Pattern: Scope Control
```bash
# Before making changes
git status | wc -l  # Should be ≤ 5 files
git diff --stat     # Should be ≤ 200 lines
```

### Pattern: Evidence Capture
```bash
# Capture API response
bash kiro-rails/scripts/capture-evidence.sh api "Login endpoint working"

# Capture test results
bash kiro-rails/scripts/capture-evidence.sh test "All unit tests passing"

# Capture integration test results
bash kiro-rails/scripts/capture-evidence.sh integration "API contract tests"
```

## Emergency Procedures

### DRS Dropping
1. Run `bash kiro-rails/scripts/diagnose.sh`
2. Fix highest-impact issues first
3. Re-run DRS check

### Scope Exceeded
1. `git status` to see all changes
2. Revert non-essential files
3. Complete current feature only

### Confidence Low
1. Stop and document uncertainty
2. Create minimal test case
3. Ask specific question

## Success Metrics
- **DRS ≥ 85** Deployable
- **Evidence < 2 hours old** Fresh
- **All tests passing** Validated
- **Real services connected** Integrated
- **Scope within limits** Controlled

Remember: **Ship working code, not perfect code.**