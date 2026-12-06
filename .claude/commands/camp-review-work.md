Get a careful second opinion on the work in progress, the way a senior developer would review a pull request before it merges.

1. **Collect the change:** on a feature branch, everything since `main` (`git diff main...HEAD` plus uncommitted changes); on `main`, the uncommitted changes and any commits not yet pushed.

2. **Hand it to a reviewer subagent** (Agent tool, Opus, told to think hard). Give it the diff, the `scope.md` stories this work is for, `CLAUDE.md` and `working-principles.md`. Ask it to check, citing file and line:
   - **Correctness:** does it do what the stories say? Bugs, edge cases, broken flows.
   - **Security:** every read of user data goes through the signed-in user; no secrets in code; nothing personal in logs or Honeybadger context.
   - **Tests:** written for each layer (model → controller → view → job → agent), Tier 1 depth where money or data is at stake, no external calls in tests.
   - **Conventions:** plain Rails per CLAUDE.md, string-backed enums, append-only migrations, no unasked-for gems or scope.
   - **Docs:** `scope.md` reflects what's being built.
   It reports findings only. It changes nothing.

3. **Verify before reporting.** Re-check each finding against the code yourself; drop anything that doesn't hold up. Run the suite.

4. **Report to the human**, most serious first, each in one plain sentence: what's wrong, and what goes wrong for a user if we ship it. Then the test result. If nothing survived, say so in one line.

5. **One question, then stop:** "Want me to fix these?" Fix only after a yes, red-green as usual.
