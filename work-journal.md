# Work Journal — gsd-camp-foundation-app

> Machine-wide session digests (`/session-digest`). Meta-log of *how* this was built with AI —
> decisions, method, friction, pace, human steering. Pattern-mining substrate, uniform across all projects.

---

## 2026-11-26 — Foundation build

**Author:** [github.com/jcdavison](https://github.com/jcdavison), with Claude Code. A real entry, kept as an example of the format.

**Shipped (1 line):** clone-and-run Docker Rails foundation (`./camp`): Ruby 4, Rails 8.1, magic link, Railway single-DB, Ahoy, Honeybadger + MCP, GSD workflow files.

**Decisions & why:**
- Claude runs inside the container with permission prompts off: the container is the sandbox; `git commit`/`push` stay denied.
- Hosted Honeybadger MCP over self-hosted Docker: nothing to install, no token in the repo.
- Dropped Node: native installers for Claude Code and Railway.
- Removed `master.key` from the template: every clone would otherwise share one secret.

**Method / reach-for:** subagent survey of arc/go/hiMessage → curriculum docs → build. Ported proven fixes from go (Solid schema bootstrap, Ahoy pattern, browser UA in tests) instead of re-deriving them. Verified with a cold `./camp`, curl end-to-end sign-in, and a Railway-style prod container run.

**Friction:** `--skip-bundle` silently skipped the Solid, importmap, Turbo and Stimulus installers. A host app on :3000 masked a dead server. Double-escaped magic link in letter_opener. Perl ate `@honeybadger` in CLAUDE.md.

**Human steer:**
- Claude pinned Ruby 3.2.2 to match old repos → "needs to be Ruby 4, verify stable tip" → foundation on current Ruby/Rails.
- Claude pitched "upgrade an app to Ruby 4 as a live demo" → "we aren't teaching CS, we are teaching my process for using CC" → curriculum stays on the workflow.
- Observability was missing → "ahoy, honeybadger and honeybadger mcp baked in" → day-0 monitoring + Claude reads prod errors.

**Fast wins:** a Rails foundation verified for production in under an hour. go's Aug 30 prod bug was prevented here by porting its fix.

**Quotable:** "you have to write it down correctly on the first pass"
