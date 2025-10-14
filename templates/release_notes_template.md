# Release Notes Template

This template is used by the smart release system to generate consistent release notes.

---

## Structure:

```markdown
## v{VERSION} - {DATE}

### 🐛 Fixed
- [BR-XXX] Brief description of bug fix
- [BR-YYY] Another bug fix description

### ✨ Added
- [FR-XXX] New feature description
- New functionality description

### 🔧 Changed
- Improvement or refactor description
- Performance optimization description

### 📚 Documentation
- Documentation update description
- Guide additions or improvements

### ⚠️ Breaking Changes
- Breaking change description (major version bump)
```

---

## Guidelines:

### Bug Fixes (🐛)
- Always include BR-XXX reference if available
- Start with action verb (Fixed, Resolved, Corrected)
- Be specific about what was fixed
- Example: `[BR-002] Printer status not refreshing after reconnection`

### Features (✨)
- Include FR-XXX reference if available
- Highlight user-facing benefits
- Use present tense
- Example: `[FR-015] Multi-printer support with role-based routing`

### Changes (🔧)
- Improvements, refactors, optimizations
- Internal changes that affect performance/maintainability
- Example: `Optimized printer list layout for better space efficiency`

### Documentation (📚)
- Only significant doc changes
- Don't mention minor typo fixes
- Example: `Added comprehensive Firebase distribution guide`

### Breaking Changes (⚠️)
- API changes that break backward compatibility
- Required migration steps
- Example: `Changed printer config format - migration required`

---

## Version Bumping Rules:

| Change Type | Bump | Example |
|------------|------|---------|
| Breaking changes | **major** | 2.6.0 → 3.0.0 |
| New features | **minor** | 2.6.0 → 2.7.0 |
| Bug fixes | **patch** | 2.6.0 → 2.6.1 |
| Docs/Refactor only | **build** | 2.6.0+215 → 2.6.0+216 |

---

## Commit Message Mapping:

```
feat: New feature           → ✨ Added (minor bump)
fix: Bug fix                → 🐛 Fixed (patch bump)
refactor: Code refactor     → 🔧 Changed (build bump)
docs: Documentation         → 📚 Documentation (build bump)
chore: Maintenance          → (not included in notes)
BREAKING CHANGE:            → ⚠️ Breaking Changes (major bump)
```

---

## Examples:

### Good Release Notes:

```markdown
## v2.6.1 - 2025-10-13

### 🐛 Fixed
- [BR-002] Printer status not refreshing after reconnection - automatic reconnection now working
- [BR-003] App crash on startup with WiFi printer configured - added error handling
- [BR-005] Grey area appearing during WiFi printer scanning - added loading states
- [BR-004] Printer name text overflow in settings list - redesigned layout

### 🔧 Changed
- Optimized printer list layout reducing space usage by 40%
- Improved error handling for network operations
```

### Bad Release Notes:

```markdown
## v2.6.1 - 2025-10-13

- bug fixes
- improvements
```

---

**Used by:** `scripts/generate_release_notes.sh`
**Output to:** `release_notes.txt`
