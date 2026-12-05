Look at `git diff` (staged and unstaged) and recent log. Summarize what was built this session based on our conversation history.

1. **Stage** all relevant changed files (do NOT commit).

2. **Tick off completed scope.** In `scope.md`, change `- [ ]` → `- [x]` for every user story fully delivered and tested this session. Do not check a box for partial or untested work. scope.md doubles as the live coverage map, so this must stay honest.

3. **Update `product-output-logs.md`** — two parts:
   - **"How This App Works"** section: bring it current so it describes, in terse present tense, what the running system does *today* (capabilities, not history). Maintain it per-session — do not let it drift and reconstruct at the end.
   - Append a new **dated changelog** section covering: what was asked, what was done, approximate token usage, and a `#### Changes` table (do NOT include a "Files Changed" section — that's in the git diff):

     ```
     #### Changes

     | Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
     |---|:---:|:---:|:---:|:---:|:---:|
     | Brief one-line description of each thing built or fixed | 🔧 | | | | |
     ```

     One row per distinct change; emoji in the relevant column(s) (a row may have more than one). 🔧 feature, 🐛 fix, ⚡ perf/refactor, 🔒 security, ❌ removal. Keep descriptions to one line.

   - End the changelog entry, right under the Changes table, with the review run from step 7 as one code line wrapped in ✅ (or ❌ if anything failed or errored):

     ```
     `✅ 13 runs, 42 assertions, 0 failures, 0 errors, 0 skips ✅`
     ```

4. **Update `time-log.md`** — close out (or add) this session's row: date, session name, start/end, duration, short note. Update the running total. Use the real clock (`date`), never an estimate.

5. **Data guard** (quick scan): if any seed data, fixtures or screenshots were added, confirm they are FABRICATED (no real names, emails, addresses or customer data), and that no secrets or API keys were added outside `.env`. Flag anything suspect.

6. **Stage** `scope.md`, `product-output-logs.md`, and `time-log.md`.

7. **Run the full test suite** (`rails test`) and output results under a `### Test Suite Compliance` heading: run count, assertion count, failures, errors, skips. Record this run as the ✅ line at the end of the changelog entry, then re-stage `product-output-logs.md`.

8. **Only if the suite is fully passing AND coverage looks appropriate** for the changes (auth gates, happy paths, data-ownership rules, and Tier 1 money/data logic per CLAUDE.md), offer a proposed commit message the user can run themselves. If there are failures/errors or coverage looks thin, give feedback on what to fix or add first — do NOT offer a commit message.

9. **Run `/session-digest`** as the final step — regardless of whether the suite passed or a commit was offered. It appends the meta-log entry (how we worked) to project-local `work-journal.md`. Closing a session is one command.

Format everything for human readability. Do NOT run `git commit`.
