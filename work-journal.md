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

---

## 2026-12-04 — Student setup path: keys, the camp, sign-up

**Shipped (1 line):** walked the student path through Mailgun/Railway keys; fixed the Railway volume and Claude state persistence; "the camp" naming; one-form sign-up; `api_accounts.md`.

**Decisions & why:**
- Mailgun sandbox for class, own domain later: free, no card; 5 authorized recipients is enough to prove the bridges.
- Not SendGrid: free plan died 2025-05; long term students should use the stack I inherit.
- Secrets typed by the student, never pasted to Claude: chat is the leak.
- `camp:/app$` over `gsd-camp`/`camp-shell`: name the place after the command; "gsd" collides; no "container" jargon.
- Sign-in = sign-up (find-or-create): first deploy needs self sign-up; removes the runner step.

**Method / reach-for:** play the student from an empty codebase; `/shot` screenshots as bug reports; `dig` to confirm DMARC; `ls -la` inside the container to find ownership; red-green for sign-up; read unexplained diffs before staging.

**Friction:** ran Claude on the host (rbenv error), not in the camp. `railway login` blocked by a root-owned volume. Mailgun's own test mail quarantined to spam. Overnight session: the time log can't give active hours.

**Human steer:**
- Claude treated letter_opener as a given → "i never actually specified that and it will confuse beginners" → dev mail moving to real Mailgun.
- Claude framed Mailgun as a live lesson → "too many small detailed questions… wrecks learning" → manual + my configured key as fallback.
- Claude taught "shell vs container" → "teaching non devs about different shells… is complex" → two places: your computer, the camp.
- Claude defended the `:async` dev default → "what is the benefit… if psql handles it all?" → dev matches prod.

**Fast wins:** volume-ownership and Claude-state bugs found and fixed in minutes from one pasted error.

**Quotable:** "i want stacks in better shape when they get to me"

---

## 2026-12-06 — Camp status, connect, no fake inbox

**Shipped (1 line):** optional setup reads optional; pre-open-source review (history clean); letter_opener gone, dev mail is real Mailgun.

**Decisions & why:**
- Optional items listed after ✅, never ⚠️: a beginner treats every warning as a blocker.
- No history rewrite: full secret scan clean, commits use the noreply email.
- letter_opener removed outright, not just hidden: "catch and reroute" is a concept beginners shouldn't need.
- Dev raises on mail failure: a broken Mailgun setup must be loud.

**Method / reach-for:** two Claudes (host + camp), host reviews camp's diff; red-green on `brief`; `git log -p --all` secret grep before open sourcing; `docker volume ls` to answer where state lives.

**Friction:** silent image rebuild looked like a hung `./camp`. Camp Claude left key files untracked. Terminal wouldn't scroll back: had to re-summarize short.

**Human steer:**
- Claude listed letter_opener cleanup as doc drift → "get rid of letter opener completely" → tool, route, seed user and fallback removed, not reworded.
- Status nagged about Honeybadger → "should have optional feedback" → required vs optional split.

**Fast wins:** full pre-release review and secret scan in minutes.

**Quotable:** "a confusing tool to anyone who doesn't understand catch and reroute the request"
