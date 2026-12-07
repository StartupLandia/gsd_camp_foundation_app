Close out the current work: document it, test it, commit it, and merge it. Plain language: the human may not be a developer.

1. **Gather what was done:** `git status`, `git diff` (and `git diff main...HEAD` on a feature branch), `git log`, and this conversation.

2. **Update `scope.md`.** Tick `- [ ]` → `- [x]` only for stories fully built and tested. Partial or untested work stays unticked. Record any change of mind under **Amendments**, dated.

3. **Update `product-output-logs.md`:**
   - **How This App Works:** bring it current, terse present tense, what the system does today.
   - Append a dated changelog entry: what was asked, what was done, approximate token usage, and a changes table:

     ```
     #### Changes

     | Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
     |---|:---:|:---:|:---:|:---:|:---:|
     | One line per distinct change | 🔧 | | | | |
     ```

     🔧 feature, 🐛 fix, ⚡ perf/refactor, 🔒 security, ❌ removal. A row may have more than one.
   - End the entry with the test line from step 5: `` `✅ 13 runs, 42 assertions, 0 failures, 0 errors, 0 skips ✅` `` (❌ instead of ✅ if anything failed or errored).

4. **Data guard:** any new seed data, fixtures or screenshots are fabricated (no real names, emails or customer data); no secrets outside `.env`. Flag anything suspect.

5. **Run the full suite** (`bin/rails test`). Show runs, assertions, failures, errors, skips.

6. **Append to `work-journal.md`** (create it with a short header if missing): a dated entry that starts with a **Time** line (`**Time:** 10:11–14:15 (4h 04m) · running total 5h 44m`; start from the session-start hook, end from `date` now, never estimates; total = previous entry's total + this one), under ~200 words, about *how we worked*, not what shipped, with these headings every time: **Shipped (1 line)**, **Decisions & why**, **Method / reach-for**, **Friction**, **Human steer** (every point where the human's feedback stopped an error from compounding: what Claude was about to do → what the human said → what it averted; never skip), **Fast wins**, **Quotable** (0–2 verbatim lines from the human).

7. **Stop if it isn't ready.** If tests fail, or coverage is thin for what changed (auth gates, happy paths, data ownership, Tier 1 money/data logic), say what to fix and stop. Don't commit.

8. **Propose the commit and merge** (CLAUDE.md, **Git**): show the commit message(s), and on a feature branch, the merge into `main`. Commits are the size a senior developer would want to review: one per meaningful chunk of work, not one per edit. End the message with the Co-Authored-By line.
   **One question, then stop:** "Commit?" on `main`; "Commit and merge?" only on a feature branch.

9. **On yes:** commit; on a feature branch, `git checkout main && git merge --no-ff feature/…` and delete the branch. Run the suite once more on `main`. Report in one line.

10. **Push?** If `origin` is the human's own repo, ask "Push to GitHub?" (one question, then stop). On yes, `git push origin main` and report in one line. Pushing never deploys: that's `/camp-deploy`.
