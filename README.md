# Blueprint AI Flutter Example

**A complete working example of Blueprint AI integrated into a Flutter project.**

This repository demonstrates how to use [Blueprint AI](https://github.com/Mohamed50/blueprint-ai) - an AI-powered code quality and release automation system - in a real Flutter application.

---

## What This Example Shows

✅ **Complete Blueprint AI Setup**
- Core system installation
- **NEW (v1.0.2):** Automatic Claude Code integration
- Distribution Plugin integration
- Brief-based workflow
- Session tracking
- Automated release management

✅ **Real-World Usage**
- Example briefs (BR-001, FR-001, TD-001)
- Conventional commit format
- Automated version bumping
- Release notes generation
- Complete distribution workflow

✅ **v1.0.2 Features**
- **Automatic Claude Code loading** - Zero-configuration startup
- **Optional shell integration** - Terminal notifications
- Coding guidelines generation
- Enhanced migration analysis

✅ **v1.0.1 Validation**
- Plugin registration working correctly
- Release notes showing actual commit messages
- All automation scripts functional

---

## Features Demonstrated

### 1. Brief Management

**Example Briefs Included:**
- `BR-001` - Dark Mode Support (Bug/Enhancement)
- `FR-001` - User Profile Screen (Feature Request)
- `TD-001` - State Management Refactoring (Technical Debt)

### 2. Conventional Commits

Example commits showing proper format:
```bash
feat(FR-001): add user profile screen
fix(BR-001): improve dark mode icon contrast
refactor(TD-001): migrate to provider state management
```

### 3. Automated Workflows

- **Commit Analysis:** Automatically parse conventional commits
- **Version Bumping:** Smart semantic versioning
- **Release Notes:** Auto-generated from commits
- **Distribution:** Streamlined release process

---

## Quick Start

### Prerequisites

- Flutter SDK
- Git
- (Optional) Firebase CLI for distribution
- (Optional) Fastlane for mobile builds

### Installation

1. **Clone this example:**
   ```bash
   git clone https://github.com/Mohamed50/blueprint-ai-flutter-example.git
   cd blueprint-ai-flutter-example
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Start using Claude Code (NEW in v1.0.2!):**
   ```bash
   claude
   ```

   **That's it!** Claude will automatically:
   - 🚀 Load Blueprint AI configuration
   - 📊 Show project summary
   - 💡 Recommend next task
   - ✅ Be ready for your commands

   **Zero configuration. Completely automatic.**

4. **Explore the structure:**
   ```bash
   # View briefs
   ls -la ai/briefs/

   # Check automatic loading file
   cat .claude/prompt.md

   # Check installed plugins
   ./scripts/plugin_list.sh

   # View session tracking
   cat ai/session/CURRENT_SESSION.md
   ```

---

## Project Structure

```
blueprint-ai-flutter-example/
├── .claude/                     # Claude Code integration (v1.0.2)
│   └── prompt.md               # Automatic bootstrap loader
├── ai/                          # Blueprint AI Core
│   ├── briefs/                  # Bug & feature briefs
│   │   ├── BR-001.md           # Example bug report
│   │   ├── FR-001.md           # Example feature request
│   │   └── TD-001.md           # Example technical debt
│   ├── session/                 # Session tracking
│   │   ├── CURRENT_SESSION.md
│   │   ├── BLOCKERS.md
│   │   └── DECISIONS.md
│   ├── prompts/                 # AI prompts
│   │   ├── claude_bootstrap.md # Bootstrap configuration
│   │   ├── generate_coding_guidelines.md # NEW in v1.0.2
│   │   └── migration_analysis.md
│   └── templates/               # Commit & PR templates
├── scripts/                     # Automation scripts
│   ├── analyze_commits.sh      # Analyze git commits
│   ├── bump_version.sh         # Bump version numbers
│   ├── generate_release_notes.sh
│   ├── smart_distribute.sh     # One-command distribution
│   └── ... (11 scripts total)
├── templates/                   # Release templates
│   ├── release_notes_template.md
│   └── slack_message_template.md
└── lib/                        # Flutter app code
```

---

## Usage Examples

### Analyzing Commits

```bash
./scripts/analyze_commits.sh
```

**Output:**
```json
{
  "current_version": "1.0.0+1",
  "new_version": "1.1.0+2",
  "bump_type": "minor",
  "feat_count": 2,
  "fix_count": 1,
  "refactor_count": 1,
  "br_refs": ["BR-001"],
  "fr_refs": ["FR-001"]
}
```

### Generating Release Notes

```bash
./scripts/generate_release_notes.sh
```

**Output:** `release_notes.txt`
```markdown
## v1.1.0 - 2025-10-14

### 🐛 Fixed
- [BR-001] improve dark mode icon contrast

### ✨ Added
- add user profile screen
- add dark mode support

### 🔧 Changed
- migrate to provider state management
```

### Bumping Version

```bash
# Automatic bump based on commits
./scripts/bump_version.sh auto

# Manual bump
./scripts/bump_version.sh minor  # or major, patch
```

### List Installed Plugins

```bash
./scripts/plugin_list.sh
```

**Output:**
```
🔌 Blueprint AI Installed Plugins
==================================

Found 1 plugin(s):

📦 blueprint-ai-distribution-flutter v1.0.0
   Installed: 2025-10-14
   Capabilities: distribution, versioning, release_notes, ...
```

---

## Keeping Blueprint AI Up to Date

Blueprint AI v1.0.1 includes an update system to keep your installation current.

### Check Your Version

```bash
cat .blueprint_version
```

**Output:**
```json
{
  "blueprint_ai_version": "1.0.1",
  "installed_at": "2025-10-14T07:39:23Z",
  "last_updated": "2025-10-14T08:40:59Z",
  "plugins": {
    "blueprint-ai-distribution-flutter": {
      "version": "1.0.1",
      "installed_at": "2025-10-14T08:55:45Z",
      "repo": "https://github.com/Mohamed50/blueprint-ai-distribution-flutter"
    }
  }
}
```

### Update Blueprint AI Core

```bash
# Preview what would be updated (recommended first)
./scripts/blueprint_update.sh --dry-run

# Apply the update
./scripts/blueprint_update.sh
```

**What gets updated:**
- System prompts (`ai/prompts/`)
- Templates (`ai/templates/`)
- QA checklists (`ai/checks/`)
- Documentation (`ai/CONTRIBUTING.md`)
- Scripts (`scripts/`)

**What stays preserved:**
- Your briefs (`ai/briefs/`)
- Your session data (`ai/session/`)
- Your architecture docs (`ai/context/`)
- Plugin registry

### Update Plugins

```bash
# Preview plugin update
./scripts/plugin_update.sh blueprint-ai-distribution-flutter --dry-run

# Apply plugin update
./scripts/plugin_update.sh blueprint-ai-distribution-flutter
```

### Automatic Backups

Every update creates a timestamped backup in `.blueprint_backup/`:

```
.blueprint_backup/
├── 20251014_124059/              # Core update backup
│   ├── prompts/
│   ├── templates/
│   └── ...
└── plugins/
    └── 20251014_125433_blueprint-ai-distribution-flutter/
```

### Learn More

Full documentation: [UPDATE_GUIDE.md](https://github.com/Mohamed50/blueprint-ai/blob/main/docs/UPDATE_GUIDE.md)

---

## Setting Up Blueprint AI in Your Project

Want to use Blueprint AI in your own Flutter project? Follow these steps:

### 1. Initialize Blueprint AI Core

```bash
# In your project directory
git clone https://github.com/Mohamed50/blueprint-ai.git ../blueprint-ai
../blueprint-ai/scripts/blueprint_init.sh
```

### 2. Install Distribution Plugin

```bash
./scripts/plugin_install.sh https://github.com/Mohamed50/blueprint-ai-distribution-flutter
```

### 3. Create Your First Brief

```bash
cp ai/briefs/BR-TEMPLATE.md ai/briefs/BR-001.md
# Edit BR-001.md with your bug/feature details
```

### 4. Make Conventional Commits

```bash
git commit -m "feat(BR-001): implement your feature

Detailed description of changes...

Resolves: BR-001"
```

### 5. Run Automation

```bash
# Analyze commits
./scripts/analyze_commits.sh

# Generate release notes
./scripts/generate_release_notes.sh

# Bump version
./scripts/bump_version.sh auto

# Commit and distribute
git add .
git commit -m "chore: release v1.1.0"
./scripts/smart_distribute.sh staging
```

---

## Commit Message Format

This project uses [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**
- `feat:` New feature (minor version bump)
- `fix:` Bug fix (patch version bump)
- `refactor:` Code refactoring (build number bump)
- `docs:` Documentation (build number bump)
- `chore:` Maintenance (no version bump)
- `BREAKING CHANGE:` Breaking change (major version bump)

**Examples:**
```bash
feat(BR-001): add dark mode support
fix(FR-002): resolve profile photo upload issue
refactor(TD-001): improve state management
docs: update installation guide
```

---

## Brief Types

### BR (Bug Report)
Used for bugs and enhancements.

**Example:** `ai/briefs/BR-001.md`

### FR (Feature Request)
Used for new features.

**Example:** `ai/briefs/FR-001.md`

### TD (Technical Debt)
Used for refactoring and technical improvements.

**Example:** `ai/briefs/TD-001.md`

---

## Testing This Example

### 1. Clone and Setup

```bash
git clone https://github.com/Mohamed50/blueprint-ai-flutter-example.git
cd blueprint-ai-flutter-example
flutter pub get
```

### 2. Explore Briefs

```bash
# Read example briefs
cat ai/briefs/BR-001.md
cat ai/briefs/FR-001.md
cat ai/briefs/TD-001.md
```

### 3. View Commit History

```bash
git log --oneline
```

### 4. Test Automation Scripts

```bash
# Analyze commits
./scripts/analyze_commits.sh

# Generate release notes
./scripts/generate_release_notes.sh
cat release_notes.txt

# Test version bumping (won't modify git)
./scripts/bump_version.sh minor
git checkout pubspec.yaml  # revert change
```

### 5. Verify Plugin Installation

```bash
# List plugins
./scripts/plugin_list.sh

# Check plugin metadata
cat ai/plugins/installed.json
```

---

## What Makes This Example Special

### 1. Complete Setup
- Not just code snippets - a full working project
- All systems integrated and tested
- Real commit history showing workflow

### 2. Real-World Scenarios
- Multiple brief types (BR, FR, TD)
- Various commit types (feat, fix, refactor)
- Practical examples you can copy

### 3. Validation of v1.0.1
- Tests the latest bug fixes
- Confirms plugin registration works
- Verifies release notes generation
- Proves automation is functional

### 4. Learning Resource
- Demonstrates best practices
- Shows complete workflows
- Includes helpful comments
- Acts as living documentation

---

## Validation Report

This example project confirms Blueprint AI v1.0.1 works correctly:

**✅ Tests Passed:**
- Plugin installs and registers correctly
- Commit analysis parses all types
- Release notes show actual commit messages (not template text)
- Version bumping calculates correctly
- All automation scripts execute without errors

**Metrics:**
- Installation time: < 5 minutes
- Commit analysis: < 1 second
- Release notes generation: < 1 second
- Version bumping: < 1 second

---

## Documentation

### Blueprint AI Documentation
- **Core:** [Blueprint AI README](https://github.com/Mohamed50/blueprint-ai)
- **Distribution Plugin:** [Plugin README](https://github.com/Mohamed50/blueprint-ai-distribution-flutter)
- **Setup Guide:** [INSTALLATION.md](https://github.com/Mohamed50/blueprint-ai-distribution-flutter/blob/main/docs/INSTALLATION.md)
- **Usage Guide:** [USAGE.md](https://github.com/Mohamed50/blueprint-ai-distribution-flutter/blob/main/docs/USAGE.md)
- **Troubleshooting:** [TROUBLESHOOTING.md](https://github.com/Mohamed50/blueprint-ai-distribution-flutter/blob/main/docs/TROUBLESHOOTING.md)

### This Example
- Example Briefs: `ai/briefs/`
- Session Tracking: `ai/session/`
- Script Documentation: Each script has usage info in header

---

## Support

- **Issues:** [GitHub Issues](https://github.com/Mohamed50/blueprint-ai/issues)
- **Discussions:** [GitHub Discussions](https://github.com/Mohamed50/blueprint-ai/discussions)
- **Core Repo:** https://github.com/Mohamed50/blueprint-ai
- **Plugin Repo:** https://github.com/Mohamed50/blueprint-ai-distribution-flutter

---

## License

MIT License - See [LICENSE](LICENSE) file

---

## Contributing

Contributions welcome! This example helps new users understand Blueprint AI.

Ideas for improvements:
- More brief examples
- Additional workflow scenarios
- Better documentation
- Screenshot/GIF demonstrations
- Video walkthrough

---

## Credits

**Blueprint AI** - Created to manage 210+ releases of a production Flutter app

**This Example** - Demonstrates v1.0.2 with automatic Claude Code integration

---

**Version:** 1.2.0
**Blueprint AI:** v1.0.2
**Last Updated:** 2025-10-14
**Status:** ✅ Production Ready

**New in v1.0.2:**
- 🤖 Automatic Claude Code integration (.claude/prompt.md)
- 📘 Optional shell notifications
- 🎯 Coding guidelines generation
- 🔄 Enhanced migration analysis
- ✨ Zero-configuration startup

---

**Happy Building! 🚀**
