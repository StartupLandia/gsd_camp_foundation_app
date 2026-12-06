Pick up work in progress after a break. Plain language: the human may not be a developer.

1. **Rebuild the picture** from the repo, not memory: current branch, `git status`, `git diff`, `git log main..HEAD` (if on a feature branch), the unchecked stories in `scope.md` this work is for, and the latest `product-output-logs.md` entry.

2. **Run the test suite** (`bin/rails test`) so we know where we stand.

3. **Brief the human** in a few lines:
   - What we're working on (the story from `scope.md`) and which branch.
   - What's done, what's left, in build order (model → controller → view → background job → agent).
   - Test state: green, or what's failing and whether that's an expected red step.

4. If there's nothing in progress (clean tree, on `main`), say so and suggest `/camp-start-work`.

5. **One question, then stop:** "Keep going with <next step>?" Continue only after a yes. Stay inside this work: anything new goes to `scope.md` for later, not into this branch.
