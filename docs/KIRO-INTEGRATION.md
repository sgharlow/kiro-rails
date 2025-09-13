# Kiro Rails + Specification-Driven Development

## The Perfect Combination

Kiro Rails now integrates seamlessly with AWS Kiro's specification-driven development approach, creating a comprehensive framework that addresses ALL major AI coding pitfalls.

## How They Work Together

### 1. Specification Files (The Plan)
**From Kiro's native structure:**
- Located in `.kiro/specs/PROJECT_NAME/`
- `requirements.md` - Defines WHAT to build
- `design.md` - Specifies HOW to build it
- `tasks.md` - Breaks down the STEPS
- **Supports multiple projects** in one repository

### 2. Rails Constraints (The Guardrails)
**From Kiro Rails framework:**
- Time gates (30-minute mock timeout)
- Scope limits (5 files, 200 lines)
- DRS scoring (deployability metrics)
- Evidence requirements (proof of functionality)

### 3. Combined Power
Together, they prevent:
- **Scope Creep** - Requirements.md defines exact boundaries
- **Architecture Drift** - Design.md locks in the approach
- **False Progress** - Tasks.md + DRS scoring ensures real advancement
- **Contract Breaking** - Design.md + contract checker preserves interfaces
- **Mock Addiction** - 30-minute timeout forces real implementations

## Problem-Solution Matrix

| Problem | Kiro Files | Kiro Rails | Combined Solution |
|---------|------------|------------|-------------------|
| Takes shortcuts with mocks | - | 30-min timeout | Forces real services after setup |
| Deviates from architecture | design.md | Contract checker | Validates all changes against spec |
| Adds unnecessary features | requirements.md | 5-file limit | Scope locked by both spec and limits |
| False sense of progress | tasks.md | DRS scoring | Measurable progress + deployability |
| Changes module contracts | design.md | Contract validator | Prevents interface breaking |

## Workflow Integration

### Starting a Project
```bash
# 1. Initialize with specifications
bash kiro-rails/scripts/init.sh
# Detects or creates .kiro/specs/PROJECT_NAME/ structure

# 2. Set active project (if multiple)
echo 'my-project' > .kiro-active

# 3. Define your project
# Edit files in .kiro/specs/my-project/

# 4. Start Kiro session
"Using Kiro Rails. Read KIRO.md and specs in .kiro/specs/my-project/"
```

### During Development
```bash
# Detect active project
bash kiro-rails/scripts/detect-kiro-project.sh

# Regular checks (every 30 minutes)
bash kiro-rails/scripts/check-specification.sh  # Auto-detects project
bash kiro-rails/scripts/verify.sh               # Rails compliance
bash kiro-rails/scripts/check-drs.sh           # Includes spec scoring

# On changes
bash kiro-rails/scripts/check-contracts.sh     # Interface integrity
```

### Before Deployment
```bash
# Comprehensive validation
bash kiro-rails/scripts/ready-to-deploy.sh
# Checks both specification alignment AND deployability
```

## Scoring System

### Total Score: 100 points

#### Specification Compliance (15 points)
- requirements.md present: 5 points
- design.md present: 5 points
- tasks.md present: 5 points

#### Critical Checks (70 points)
- Real services connected: 20 points
- Tests passing: 15 points
- Integration tests: 15 points
- Error handling: 10 points
- No mocks/TODOs: 10 points

#### Good Practices (15 points)
- Documentation: 3 points
- Fresh evidence: 7 points
- Scope control: 5 points

**Target: ≥85 points for deployment**

## Benefits of Integration

### For AWS Kiro Users
1. **Specification Enforcement** - Kiro can't deviate from the plan
2. **Progress Tracking** - Tasks.md shows what's done, DRS shows if it works
3. **Contract Safety** - Design.md defines contracts, Rails enforces them

### For Development Teams
1. **Predictable Delivery** - Clear specs + hard constraints = on-time delivery
2. **Quality Assurance** - Can't ship until both specs met AND code deployable
3. **Reduced Review Time** - Small, focused changes aligned with design

### For Production
1. **No Surprises** - What's specified is what's built
2. **Working Code** - DRS ensures deployability
3. **Maintained Contracts** - Interfaces remain stable

## Best Practices

### 1. Define Before Building
- Complete specification files BEFORE starting
- Be specific about interfaces in design.md
- Make tasks.md items measurable

### 2. Check Frequently
- Run specification check every 30 minutes
- Update tasks.md as you complete items
- Capture evidence immediately after milestones

### 3. Trust the Process
- Let Rails stop you when violating specs
- Fix violations immediately (don't accumulate)
- Use DRS score as your north star

## Common Scenarios

### Scenario: Kiro Suggests New Feature
**Without Integration:** Kiro adds feature, scope explodes
**With Integration:**
```
Kiro: "Should we add feature X?"
Rails: "Not in .kiro/specs/PROJECT/requirements.md - violation!"
Result: Scope maintained
```

### Scenario: Kiro Changes Interface
**Without Integration:** Breaking change ships to production
**With Integration:**
```
Kiro: "Updating API response format..."
Rails: "Contract change detected! Check .kiro/specs/PROJECT/design.md"
Result: Interface preserved or properly migrated
```

### Scenario: Kiro Uses Mocks
**Without Integration:** Mocks become permanent
**With Integration:**
```
30 minutes pass...
Rails: "Mock timeout! Connect real service now"
Result: Real integration guaranteed
```

## Troubleshooting

### "Specification score is 0"
- Run: `bash kiro-rails/scripts/init.sh`
- Create Kiro project structure when prompted
- Edit files in `.kiro/specs/PROJECT_NAME/`

### "Multiple projects detected"
- Set active: `echo 'PROJECT_NAME' > .kiro-active`
- Scripts will then use the specified project

### "No Kiro specifications found"
- Kiro Rails requires `.kiro/specs/PROJECT_NAME/` structure
- Run: `bash kiro-rails/scripts/init.sh` to create

### "Contract violations detected"
- Check design.md for intended interfaces
- If change is intentional, update design.md
- Run integration tests to verify

### "DRS score too low"
- Check specification compliance first
- Address critical issues (mocks, tests)
- Capture fresh evidence

## Summary

The integration of Kiro's specification-driven development with Kiro Rails creates an unbreakable framework for AI-assisted development:

- **Specifications** tell Kiro WHAT and HOW
- **Rails** ensure it's done RIGHT and DEPLOYABLY
- **Together** they deliver WORKING SOFTWARE ON TIME

This is not just about preventing mistakes - it's about channeling AI's power toward predictable, reliable software delivery.