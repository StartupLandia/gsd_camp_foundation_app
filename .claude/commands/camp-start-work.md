Start a new piece of work. Plain language throughout: the human may not be a developer (see `working-principles.md`).

1. **Check the work state** (`git status`, current branch). If anything is uncommitted or a feature branch is unfinished, stop: say what's in progress in one sentence and ask whether to `/camp-continue-work` or `/camp-finish-work` first. Never start new work on top of unfinished work.

2. **Agree what we're building.**
   - Read `scope.md`. If the human named the work, find it there. If not, propose the next unchecked stories from the lowest incomplete build layer (`[L1]` before `[L2]`), highest priority first, grouped by the model or flow they touch.
   - If the work isn't in `scope.md` yet, write it there first as user stories (`- [ ] As a … I can … so that …`), and record any change of mind under **Amendments**. Nothing gets built that isn't written in `scope.md`.
   - Read the code the work touches. Then brief the human, short: what we'll build, what exists today, anything surprising, and your plan in build order (model → controller → view → background job → agent; see CLAUDE.md).

3. **Pick the branch** (CLAUDE.md, **Git**). Say which and why in one line: "This is a new feature, so I'll work on its own branch, `feature/…`" or "This is a small fix, so I'll do it on `main`." Create the branch after the human agrees.

4. **One question, then stop:** "Ready to start?" Build only after a yes.
