Distill THIS session into a terse, dated entry appended to `work-journal.md` in the current project root. Keep the format identical in every project so journals can be compared across all your work.

**This is a meta-log about *how we worked*, not *what shipped*.** `product-output-logs.md` already records features. This captures the collaboration: decisions, reasoning turns, where I was fast, what I reached for, friction, method, and where I *steered the system off an error*. Curate — do not transcribe.

## Steps

1. **Source the session.** Distill from our live conversation history. If context was summarized, read the raw transcript JSONL at `~/.claude/projects/<encoded-cwd-path>/*.jsonl` (path = cwd with `/` → `-`) for the full record.

2. **Create `work-journal.md` if absent**, with this header:
   ```
   # Work Journal — <project name>

   > Machine-wide session digests (`/session-digest`). Meta-log of *how* this was built with AI —
   > decisions, method, friction, pace, human steering. Pattern-mining substrate, uniform across all projects.
   ```

3. **Append one dated entry** in EXACTLY this shape (keep every heading, even if a line is "none" — uniformity matters more than brevity):

   ```
   ---

   ## <YYYY-MM-DD> — <session name, matching time-log.md>

   **Shipped (1 line):** what materially changed this session.

   **Decisions & why:** the judgment calls — options weighed, what won, the reason. One bullet each.

   **Method / reach-for:** tools, commands, patterns, or moves I used to get there (e.g. "scaffold-first", "/next-todo to scope", "red-green", "delegated search to subagent"). This is the reusable how.

   **Friction:** what was slow, wrong, redone, or fought against. Honest. This is where the content lives.

   **Human steer (highest-value section — never skip):** every point where MY corrective or guiding feedback stopped the system from folding in an error that would have compounded — architectural, UX, or method. These are the moments the human materially changed the trajectory; capture them even when small, because in aggregate they're the whole argument for a human in the loop. For each: what the system was about to do → what I said → the error/debt it averted. Examples of the genre: catching that a proposed `Comment` model was really the existing `Note` wearing a second name (a duplicate-record-type error that would have fractured search forever) → collapse to one polymorphic model; the system reaching for a headless browser to debug a trivial drag bug and me saying "just console.log it" (over-engineered method → 30-second fix); rejecting an auto-titled placeholder card in favor of "empty title, open the modal." Write "none" only if I genuinely never redirected the system this session.

   **Fast wins:** where AI collapsed hours to minutes — name the leverage.

   **Quotable:** 0–2 verbatim lines of mine that capture a principle or mindset (skip if none).
   ```

4. **Keep it under ~200 words per entry.** Terse present-tense fragments beat prose. If nothing fits a heading, write "none."

5. **Do NOT commit.** Just write the file and show me the entry you appended.
