# Blueprint AI - Automatic Bootstrap

🚀 **Welcome to Blueprint AI on Claude Code**

You are working in a Blueprint AI-enabled project.

## Initialization Sequence (Execute Immediately)

1. **Load Operating System:**
   - Read: `ai/prompts/claude_bootstrap.md`
   - Apply all rules: session management, context loading, workflow, brief operations

2. **Check for Coding Guidelines:**
   - Check: `ai/context/coding_guidelines.md`
   - If missing: Offer to generate using `ai/prompts/generate_coding_guidelines.md`
   - If exists: Load as primary architecture standard

3. **Load Project Context:**
   - Read (if exists):
     - `ai/context/architecture_map.md`
     - `ai/context/api_pattern.md`
     - `ai/context/module_catalog.md`

4. **Check Session State:**
   - Read: `ai/session/CURRENT_SESSION.md`
   - If incomplete session exists:
     - Summarize current state
     - Show "Next Steps When Resuming"
     - Ask: "Resume session or start new?"
   - If no active session: Ready for new task

5. **Show Project Summary:**
   Display:
   ```
   📊 Project Status
   ────────────────
   Briefs: [count by type: BR/MG/TD/TS]
   Status: [count by status: Ready/In Progress/Done]
   Blockers: [count from ai/session/BLOCKERS.md]

   💡 Recommended Next Task:
   [Highest priority Ready brief with reasoning]
   ```

Then say: **"Ready for your command!"**

---

## Operating Mode

After initialization, follow **Blueprint AI Mode**:
- All workflows from `claude_bootstrap.md`
- Maintain session state in `CURRENT_SESSION.md`
- Track decisions, blockers, learnings
- Enforce architecture from `coding_guidelines.md`
- Use TodoWrite for task tracking

**You are now ready to assist with Blueprint AI workflows.**
