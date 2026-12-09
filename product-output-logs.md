# <App Name> — Product Log

> Maintained by Claude Code every session (`/review-and-document`).
> Two parts: what the system does **today**, and a dated log of what changed.

**Author:** [github.com/jcdavison](https://github.com/jcdavison) (GSD Camp Foundation App). Replace with your name when you fork.

---

## How This App Works

<!-- Present tense. Capabilities, not history. Updated every session, never reconstructed at the end. -->

A Rails 8 app. One form at `/users/sign_in` signs in or signs up: enter any email, get a magic
link (no passwords), click it, stay signed in for 90 days. An unknown email gets an account on
the spot; an invalid one gets an error and nothing is created or sent. Mail goes through Mailgun in
dev and prod alike; there is no local fake inbox and no seeded user.

Development has the same shape as production: one Postgres holds the app tables plus Solid
Queue, Cache and Cable. `bin/prepare-db` sets the database up the same way everywhere (called by
`bin/dev`, `./camp`'s first run and `./camp reset` locally, and the Docker entrypoint on Railway). Jobs run inside Puma when
`SOLID_QUEUE_IN_PUMA=1`.

`./camp enter` (or plain `./camp`) enters "the camp"; `./camp leave` (or `exit`, or `./camp exit`) returns. Inside, every `./camp` message says what to do next; an unknown command lists the real ones. The camp is (green `camp:/app$` prompt): the Docker dev environment where Claude
Code runs (Opus, low effort). Every `./camp …` command works from your computer or inside the
camp. `./camp status` (and `/camp-status` in Claude) reports ready-to-build and ready-to-deploy:
❌ required (incl. GitHub: authenticated with write access to `origin`, where `origin` is the owner's own repo; the template `StartupLandia/gsd_camp_foundation_app` passes only for its admin, the master builder; and the owner's repo private, where a public one gets a developer-in-the-loop talk before Claude offers to make it private), ⚪ optional (Honeybadger);
every camp entry prints the checks as a table, one line each, plus a verdict line.
`./camp connect github|railway` logs in without a browser in the camp. Claude, GitHub and
Railway logins persist in Docker volumes. In the camp, git pushes over HTTPS with the `gh` login, even
for `git@github.com:` remotes (the camp has no SSH). Settings live in `.env`, started from `seed/.env.seed`, which has two labelled sections: not
secret (identity, domains, ports) and secrets (API keys, `SECRET_KEY_BASE`: protect, protect, protect);
`OWNER_NAME` / `OWNER_EMAIL` stamp git commits, and Claude offers to fill them from GitHub.
`SECRET_KEY_BASE` is generated into `.env` by `./camp` when blank, unseen; a blank value never
crashes dev. Every other `.env` value is a secret the owner types; Claude never prints them. The camp reads `.env` only when it starts: after any change Claude says restart (`/exit`, `exit`, `./camp claude --continue`, which reopens the conversation); a restart also closes other camp windows. `./camp claude` passes any Claude flags through.

Work runs through four Claude commands `/camp-start-work` (agree it, write it into `scope.md`,
pick a branch), `/camp-continue-work`, `/camp-review-work` (senior-level subagent review) and
`/camp-finish-work` (docs, tests, journal, then commit + merge after one yes, then push after another).
The owner is the founder whose app this is; the master builder maintains the template and its practices (`working-principles.md`). When an owner's copy still points at the template, `/camp-status` creates their own GitHub repo: under their name or an organization, private or public. Claude manages git:
feature branches for large work, `main` for small fixes, commits sized for human review. Features
are built in layers: model → controller → view → background job → agent. Stuck owners run `/camp-help "…"`: Claude tries to fix it, searches the template's public GitHub
Discussions (Q&A) for a past answer, else drafts a cleaned question (nothing private) and posts it
with the owner's GitHub login after one yes. Undecided ideas wait in
`candidate-scope.md` and move into `scope.md` only once decided.

`/camp-deploy` puts the app live on Railway, with Claude driving: creates or links the project,
adds Postgres and the app service, then adds only what Railway is missing (Postgres reference by its real name, a `*.up.railway.app` domain on port 80,
`SOLID_QUEUE_IN_PUMA=1`, a production-only `SECRET_KEY_BASE` generated unseen, and `.env` keys
copied by name, never shown), deploys clean `main` with `railway up` (a push to GitHub never deploys), waits for the new deploy, then retries `/up` for up to 2 minutes.
The owner's only Railway step is signing up. It never overwrites anything Railway already has, so a custom domain
(`APP_HOST`) is safe. `prerequisites.md` lists what each stage needs: build, deploy (pre-launch,
Railway address) and launch (Cloudflare domain, `APP_HOST`, Mailgun off sandbox).

The README is the front door: what GSD Camp is (gsdcamp.ai), the 5 pillars, a Mac beginner's Get started (Docker → **Use this template**, public at first → git → clone → `./camp` → `./camp claude`), screen setup (Raycast tiling, iTerm2 split panes), the work commands, community (workshops, day-0 developer risk check), then reference.

`/camp-shot` shows Claude the owner's newest screenshots (`/camp-shot 2`, `/camp-shot why is this gray?`).
`./camp` asks once (with consent; change it with `./camp shots`) which folder screenshots save to
(`CAMP_SHOTS_DIR` in `.env`, never sent to Railway); Dropbox/iCloud folders work. While the camp
runs, a host-side copier (`bin/camp-shots`) copies the 10 newest images into gitignored, dockerignored
`shots/copied/` every 3s; Claude sees only those copies. Docker can't mount macOS cloud folders, hence
copy over mount. The copier only deletes inside `shots/copied/`, empties it when the folder changes,
and stops on `./camp down` or once the container is gone. A screenshot problem never blocks `./camp`.

Every signed-in request is recorded as an Ahoy event (`controller#action`), server-side only;
Turbo prefetch is off so one click is one event. Server and browser errors and performance go to
Honeybadger when `HONEYBADGER_API_KEY` is set; Claude reads them through the Honeybadger MCP.

---

## Changelog

### 2026-11-26 — Foundation build

**Asked:** a clone-and-run Rails foundation for the GSD Camp workshop. Docker is the only install;
`./camp` gives you the whole workflow. Ruby 4 + latest Rails, Claude Code running inside the
container, one Dockerfile that works on Railway, Mailgun plus a local dev inbox, Ahoy, Honeybadger
and the Honeybadger MCP built in, and a CLAUDE.md that knows all of it.

**Done:** Ruby 4.0.9 + Rails 8.1.4.1 + Postgres 17 in Docker. `./camp` (shell, claude, server,
test, reset, down). Passwordless magic-link sign-in. letter_opener in dev, Mailgun in prod.
Single-DB Railway production (the Solid schema bootstrap ported from go). Server-side Ahoy,
Honeybadger on server and browser, and the hosted Honeybadger MCP. The GSD workflow files and
session commands. Verified: suite green from a cold start; magic-link sign-in end-to-end over HTTP;
prod image boot, redeploy and data persistence against an empty Postgres.

**Approx. tokens:** ~250k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| One-command Docker dev environment (`./camp`) with Claude Code, Railway CLI, gh, psql | 🔧 | | | | |
| Passwordless magic-link sign-in (Devise + devise-passwordless), no self-registration | 🔧 | | | 🔒 | |
| Dev inbox at /letter_opener, Mailgun in production | 🔧 | | | | |
| Single-DB Railway production: Solid Queue/Cache/Cable schemas load on first boot | 🔧 | 🐛 | | | |
| Production is never seeded | | | | 🔒 | |
| Shared master.key and credentials removed; SECRET_KEY_BASE from env | | | | 🔒 | ❌ |
| Configurable host port (`APP_PORT`) | 🔧 | | | | |
| Server-side product analytics (Ahoy), one event per signed-in request, prefetch off | 🔧 | | | | |
| Honeybadger errors + Insights, server and browser; key from env only | 🔧 | | | 🔒 | |
| Honeybadger MCP (hosted, read-only) for Claude | 🔧 | | | | |
| GSD workflow: CLAUDE.md, scope/output/test/time templates, session commands, git-commit deny | 🔧 | | | | |

### 2026-12-04 / 05 — Student setup path: keys, the camp, sign-up

**Asked:** walk the student experience from an empty codebase through every outside account
(Mailgun, Railway, Honeybadger, Twitter next week), find what breaks, and fix it. Log account
findings for review. Add self sign-up.

**Done:** `api_accounts.md` (Mailgun free/sandbox limits, DMARC spam quarantine, SendGrid
comparison). Fixed the root-owned Railway volume that blocked `railway login`. Claude state fully
in its volume. Renamed the prompt to `camp:/app$` and the docs to "your computer" / "the camp".
`.env` created on first `./camp`, nano added, secrets rule in CLAUDE.md. Claude defaults to Opus,
low effort. One-form sign-in/sign-up (test-first). Dev now matches prod: Solid Queue/Cache/Cable
on the dev Postgres via shared `bin/prepare-db` (made outside this conversation, reviewed here).

**Approx. tokens:** ~150k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| One form signs in or signs up; unknown email creates the account | 🔧 | | | | |
| Invalid email on sign-in shows an error, creates nothing, sends nothing | | 🐛 | | | |
| `railway login` failed: Railway volume was root-owned; image creates it, `./camp` re-owns on start | | 🐛 | | | |
| All Claude state (incl. `.claude.json`) kept in its volume via `CLAUDE_CONFIG_DIR` | | 🐛 | | | |
| Dev uses Solid Queue/Cache/Cable on one Postgres, same as prod (`bin/prepare-db`) | 🔧 | | ⚡ | | |
| `.env` auto-created on first `./camp`; `.env.example` adds `SOLID_QUEUE_IN_PUMA`, `SECRET_KEY_BASE` | 🔧 | | | | |
| Prompt `camp:/app$`; README and banner speak "your computer" / "the camp" | 🔧 | | | | |
| nano in the camp; README section on editing `.env` | 🔧 | | | | |
| CLAUDE.md: Claude never prints `.env` values, verifies keys by using them | | | | 🔒 | |
| Claude Code defaults to Opus, low effort (project settings) | 🔧 | | | | |
| Magic-link host: dev follows `APP_PORT`; prod uses Railway's domain automatically, `APP_HOST` overrides | | 🐛 | | | |
| `api_accounts.md`: per-service account notes for the student setup path | 🔧 | | | | |
| README: first prod user signs up in the app (manual runner step removed) | | | | | ❌ |

`✅ 13 runs, 42 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-06 — Camp status, connect, and no fake inbox

**Asked:** make optional setup read as optional, review everything uncommitted before open
sourcing Tuesday, and remove letter_opener completely ("catch and reroute" confuses beginners).

**Done:** reviewed the camp-side Claude's work (`./camp status` / `/camp-status`, `./camp connect`,
owner name/email hook, gh volume, `seed/.env.seed`, `working-principles.md`, `unix_foundations.md`)
and staged the files it left untracked. Status summary splits required from optional
(test-first). Secret scan of full history: clean, no rewrite needed. letter_opener removed: gem,
route, dev fallback, check-email link, demo seed user, docs. Dev mail is Mailgun only and raises
on failure.

**Approx. tokens:** ~80k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `./camp status` and `/camp-status`: ready-to-build / ready-to-deploy checklist, never prints secrets | 🔧 | | | 🔒 | |
| One-line status on every camp entry; optional items (Honeybadger, GitHub) no longer warn | 🔧 | 🐛 | | | |
| `./camp connect github|railway`: browserless logins; every `./camp` command works inside the camp too | 🔧 | | | | |
| Owner name/email from `.env` stamp git commits; Claude offers to fill them from GitHub | 🔧 | | | | |
| GitHub login persists in a volume; `git push` uses the gh login | 🔧 | | | | |
| `.env.example` → `seed/.env.seed`; shell settings in `config/camp.bashrc` (no rebuild to change) | | | ⚡ | | |
| `working-principles.md` and `unix_foundations.md` added | 🔧 | | | | |
| letter_opener removed: dev mail is real Mailgun, delivery errors raise | | | | | ❌ |
| `demo@example.com` seed user removed: sign up with your own email | | | | | ❌ |
| Untracked `bin/camp-status` and its test staged (clones would have broken) | | 🐛 | | | |


`✅ 31 runs, 90 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-06 — The camp work loop

**Asked:** replace `/next-todo` + `/review-and-document` with a start / continue / review / finish
loop; Claude manages branches and commits like git flow; build order model → controller → view →
job → agent; fold the time log into the journal.

**Done:** four `/camp-*` commands; CLAUDE.md gains The Work Loop, Git (feature branches vs
`main`, review-sized commits, commit only after a yes and green tests) and Build Order. Claude may
now commit and merge; push stays blocked. `time-log.md` merged into `work-journal.md` as a Time
line per entry.

**Approx. tokens:** ~40k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `/camp-start-work`, `/camp-continue-work`, `/camp-review-work`, `/camp-finish-work` | 🔧 | | | | |
| CLAUDE.md: work loop, git flow without develop, review-sized commits, build order | 🔧 | | | | |
| Claude commits and merges after the human's yes; `git push` still blocked | 🔧 | | | | |
| `/next-todo`, `/review-and-document`, `/session-digest` removed (folded into the loop) | | | | | ❌ |
| `time-log.md` folded into `work-journal.md` (Time line + running total per entry) | | | ⚡ | | ❌ |

`✅ 31 runs, 90 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-06 — Camp can push; guide

**Asked:** "how could camp be ready if I can't push?" (`git push` failed in the camp: SSH remote,
no SSH). Also a one-screen guide to everything a student needs.

**Done:** git in the camp rewrites `git@github.com:` to HTTPS and uses the `gh` login. The GitHub
status check is now required and checks write access to `origin`, so a student's clone of the
instructor repo shows "not yours" with a fix; `/camp-status` offers to create their own private repo
(`upstream` kept). `/camp-skills` guide (committed separately, logged here). Student repo strategy
(fork vs template vs private copy, license) discussed, not decided.

**Approx. tokens:** ~40k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `git push` works in the camp for SSH-style remotes (HTTPS + gh login) | | 🐛 | | | |
| Status: GitHub required, passes only with write access to `origin` | 🔧 | 🐛 | | | |
| `/camp-status` offers to create the student's own private repo, keeps `upstream` | 🔧 | | | | |
| `/camp-skills`: one-screen guide (Claude commands first, `/camp-status` at top) | 🔧 | | | | |

`✅ 35 runs, 96 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-06 — Secret key base, generated unseen

**Asked:** first fresh-clone test crashed: `secret_key_base ... got: ""` on `db:prepare`. Then: "is
there a way to set it without seeing it?"

**Done:** `bin/camp-fill-secret` writes a random secret into a blank or missing `SECRET_KEY_BASE`
(prints nothing, never replaces a value); `./camp` runs it on every start. A blank
`SECRET_KEY_BASE` now counts as unset, so dev boots; production still requires a real one. Hints,
`/camp-status`, README and CLAUDE.md no longer route the secret through Claude. Fresh-clone test
also surfaced: private repo HTTPS clone needs a token (input for the repo strategy decision).

**Approx. tokens:** ~30k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| Fresh `.env` crashed first run: blank `SECRET_KEY_BASE` now counts as unset | | 🐛 | | | |
| `./camp` generates `SECRET_KEY_BASE` into `.env`, never shown (`bin/camp-fill-secret`) | 🔧 | | | 🔒 | |
| Secret no longer passes through Claude (hints, `/camp-status`, README, CLAUDE.md) | | | | 🔒 | |

`✅ 40 runs, 113 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-06 — Camp status as a table

**Asked:** show the entry summary as a table with status icons; "Claude Code logged in" reads
oddly, name checks as states ("Claude Code authenticated").

**Done:** entry summary lists every check, one line each, icon first, then "✅ Camp ready." or
"Fix ❌ with Claude". Checks renamed as states (Claude Code authenticated, Railway authenticated,
GitHub authenticated, can push, Your name and email set, Honeybadger (optional)); `./camp status`
and `/camp-status` use the same names.

**Approx. tokens:** ~15k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| Camp entry shows status as a table: one check per line, ✅ / ❌ / ⚪ | 🔧 | | | | |
| Checks named as states ("Claude Code authenticated") across status and `/camp-status` | | | ⚡ | | |

`✅ 40 runs, 112 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-06 — Two-section .env; enter and leave

**Asked:** split the seed `.env` into non-sensitive identification and protect-at-all-costs secrets,
readable by a human; `./camp enter` for clarity, and `./camp leave` as `exit`.

**Done:** seed `.env` has two bannered sections (identity/settings vs secrets, with why they matter).
`./camp enter` = `./camp`; `./camp leave` closes the camp shell from inside (via `/proc`, since the
camp has no `ps`), and says you're already home on your computer. Shorter banner that fits the
window. Guide and README list both.

**Approx. tokens:** ~25k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| Seed `.env` in two labelled sections: not secret vs secrets | 🔧 | | | 🔒 | |
| `./camp enter` and `./camp leave` (closes the camp shell, same as `exit`) | 🔧 | | | | |
| Camp banner shortened so it no longer wraps | | 🐛 | | | |

`✅ 40 runs, 112 assertions, 0 failures, 0 errors, 0 skips ✅`


### 2026-12-06 / 07 — /camp-deploy, prerequisites, Claude runs the agents

**Asked:** set up Honeybadger; then, after Claude offered to copy a key to an unlinked Railway,
make deploy its own step: link first, copy variables by name, deploy, check live; keep the Railway
address until launch and list prerequisites (Cloudflare later); never overwrite a student's
custom domain. Also: write down that Claude, not the human, runs agents.

**Done:** Honeybadger key verified with a test error. New `/camp-deploy` skill, reviewed by a
subagent and fixed (redeploy when nothing new is pushed, wait for the new deploy, read `.env` one
line at a time, skip blank keys, real Postgres name, separate prod secret key). `camp-status`
no longer offers Railway actions. README deploy steps, `api_accounts.md` (Railway, Honeybadger),
`prerequisites.md`, working principle **Claude runs the agents**. The three deploy stories stay
open until the first real `/camp-deploy`.

**Approx. tokens:** ~120k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `/camp-deploy`: link, wire Railway, copy missing keys by name, deploy, verify live | 🔧 | | | 🔒 | |
| Add-only: never overwrite Railway variables or domains (custom domain safe) | 🔧 | | | 🔒 | |
| Production gets its own `SECRET_KEY_BASE`, generated unseen | | | | 🔒 | |
| `/camp-status` stops offering Railway linking/copying out of turn | | 🐛 | | | |
| `prerequisites.md`: build, pre-launch deploy, launch | 🔧 | | | | |
| README deploy via `/camp-deploy`; Railway + Honeybadger notes in `api_accounts.md` | | | ⚡ | | |
| Principle: Claude runs the agents; the human never manages them | 🔧 | | | | |

`✅ 40 runs, 112 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-07 — First live deploy; Claude drives Railway

**Asked:** deploy the app; prefer a "dirty" `railway up` over GitHub-linked deploys; the student
isn't a developer, so Claude drives. Then fold what we learned into `/camp-deploy`.

**Done:** first live deploy to `gsd-camp-test` (Postgres + app service created by Claude, keys
copied by name, own production secret, Railway domain), `/up` 200. `/camp-deploy` now creates the
project and services, links without menus, deploys with `railway up` by default, reads JSON with
Ruby (no `jq`), and waits out the first-boot 502s. README, prerequisites, principles and account
notes match. Added stories for `/camp-next` and a GitHub sync check. `CLAUDE.md` now says to always run the
skill itself, and that rules go in the repo, not Claude's private memory.

**Approx. tokens:** ~40k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `/camp-deploy` creates the Railway project, Postgres and app service itself | 🔧 | | | | |
| `railway up` from clean `main` is the default deploy | | | ⚡ | | |
| Ruby replaces `jq` (not in the camp) | | 🐛 | | | |
| Retry `/up` for 2 minutes after SUCCESS (first boot) | | 🐛 | | | |
| README: student's only Railway step is signing up | | | ⚡ | | |
| CLAUDE.md: always run the `/camp-*` skill itself; rules live in the repo, not Claude's memory | 🔧 | | | | |

`✅ 40 runs, 112 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-07 — Candidate scope

**Asked:** log two undecided questions rather than act: `./camp enter` in one window kicked
another out of the camp and Claude; and whether Claude should be blocked from `git push`.

**Done:** new `candidate-scope.md` for undecided ideas. Records the cause (a changed `.env` makes
Docker replace the running camp) with a `--no-recreate` option, and the `git push` deny in
`.claude/settings.json` against the students' needs, with three options.

**Approx. tokens:** ~10k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `candidate-scope.md`: undecided ideas, kept apart from `scope.md` | 🔧 | | | | |

`✅ 40 runs, 112 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-07 — Finish asks the right question

**Asked:** stop asking "Commit and merge?" when we are on `main` and there is nothing to merge.

**Done:** `/camp-finish-work` asks "Commit?" on `main`, "Commit and merge?" only on a feature branch.

**Approx. tokens:** ~5k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `/camp-finish-work` question matches the branch | | 🐛 | | | |

`✅ 40 runs, 112 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-07 — Clearer camp messages

**Asked:** `./camp` inside the camp said only "already inside", and `./camp exit` told the student to leave and then run `./camp exit`. Confusing.

**Done:** `./camp exit` leaves like `./camp leave`; "already in the camp" says how to leave; unknown commands list the real ones; "runs on your computer" only for `reset` and `down`. Tested in `test/lib/camp_script_test.rb`.

**Approx. tokens:** ~10k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `./camp exit` = `./camp leave` inside the camp | 🔧 | | | | |
| Unknown commands list real ones instead of "runs on your computer" | | 🐛 | | | |
| "Already in the camp" says how to leave | | 🐛 | | | |

`✅ 44 runs, 131 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-07 — `./camp` reset and first run load the Solid tables

**Asked:** confirm the gap found earlier was still real after the other session's changes, and fix it through the work loop.

**Done:** `./camp reset` and the first-run setup used plain `db:prepare`, which skips the Solid Queue,
Cache and Cable tables; they appeared only once `bin/dev` ran. Both now call `bin/prepare-db`, then
seed. Proved in the real camp: reset before the fix left the three tables missing; after it, all
present before any server starts; a dropped database rebuilt by the first-run path has them too.
Rebased onto GitHub `main` (10 commits from another session) before pushing.

**Approx. tokens:** ~30k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `./camp reset` and first run use `bin/prepare-db`: job, cache and cable tables exist immediately | | 🐛 | | | |

`✅ 44 runs, 131 assertions, 0 failures, 0 errors, 0 skips ✅`

---

### 2026-12-07 — Owners, the template, and push with a yes

**Asked:** find where Claude's controls conflict with "Claude handles the computer science"; stop calling people students; make sure an owner's app never pushes into the master builder's template.

**Done:** the `git push` deny is gone (human removed it); `/camp-finish-work` now asks "Push to GitHub?" after the merge, and `/camp-deploy` dropped its push-to-deploy path (always `railway up`). The GitHub check in `/camp-status` now knows the template by name: only its admin passes, so an owner with write access is still sent to make their own repo. Repo creation asks once for owner or organization, then private or public. "Student" became **owner** across the rules and skills; `working-principles.md` defines owner, master builder and GSD Camp (an event, not a role). Verified the real `gh` call returns `StartupLandia/gsd_camp_foundation_app ADMIN` on the master builder's copy.

**Approx. tokens:** ~80k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| Claude pushes after a yes in `/camp-finish-work`; push deny removed | 🔧 | | | | ❌ |
| `/camp-deploy` always deploys with `railway up`; push never deploys | | | ⚡ | | ❌ |
| GitHub check: the template counts as the owner's repo only for its admin | | 🐛 | | 🔒 | |
| Owner's repo created under their name or an org, private or public | 🔧 | | | | |
| "Student" → owner / master builder in rules, skills and docs | | | ⚡ | | |

`✅ 46 runs, 135 assertions, 0 failures, 0 errors, 0 skips ✅`

---

### 2026-12-07 — Open source: license, clean history, public template, /camp-help

**Asked:** pick a license (no liability, no reselling the template, owners keep their changes); clean the repo for publishing; give owners a way to ask for help that leaves public breadcrumbs.

**Done:** PolyForm Shield 1.0.0, licensor Startuplandia LLC; README notes Startuplandia® (Reg. 6,360,114) and GSD Camp aren't licensed. Dependabot removed (bundler-audit in CI still guards gems). Full-history audit (gitleaks + personal-data review, Opus subagent): nothing blocking. Devise's sample key comment dropped. Commit emails rewritten to the GitHub noreply address; the old repo, with its pull-request refs, kept private as `gsd_camp_foundation_app_archive`; clean history pushed to a fresh `StartupLandia/gsd_camp_foundation_app`, now public, a template, with Discussions on. New `/camp-help` command. Section 8 trademark filing tracked on the arc-todo board (#164).

**Approx. tokens:** ~90k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| PolyForm Shield license + trademark note | 🔧 | | | | |
| Dependabot config removed | | | | | ❌ |
| Devise sample secret key comment removed | | | | 🔒 | |
| Commit emails → noreply; fresh public repo without old PR refs | | | | 🔒 | |
| `/camp-help`: search Q&A, else post a cleaned public question after a yes | 🔧 | | | | |

`✅ 46 runs, 135 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-08 — /camp-shot: screenshots into the camp

**Asked:** owners can't build without showing Claude screenshots, and the camp container can't see the Mac. Ask with consent which folder (Dropbox included), then let Claude read the newest.

**Done:** `bin/camp-shots` (ask, set, sync, watch, stop) wired into `./camp` and `./camp shots`; `/camp-shot` command; `/camp-skills`, `seed/.env.seed`, CLAUDE.md `.env` exception and `/camp-deploy` never-copy list updated. First design (read-only Docker mount) failed on the owner's Dropbox folder and stopped the camp from starting; replaced by copying (scope Amendment). Live runs found two more bugs (escaped spaces in typed paths; a long folder listing aborting `./camp` silently); a senior review found nine more (deleting the owner's own files in `shots/`, stale copies after a folder change, `shots/` missing from `.dockerignore`, PID reuse, copier outliving the camp). All fixed test-first.

**Approx. tokens:** ~250k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| `./camp` asks once which screenshot folder to use; `./camp shots` changes it | 🔧 | | | 🔒 | |
| Host-side copier: 10 newest into `shots/copied/` every 3s, works with Dropbox/iCloud | 🔧 | | | | |
| `/camp-shot [N] [question]` reads the newest screenshots, warns when stale | 🔧 | | | | |
| Docker mount of the screenshot folder replaced by copying (cloud folders can't mount) | | 🐛 | | | ❌ |
| Typed or dragged paths with `\ `, quotes or trailing `/` accepted | | 🐛 | | | |
| A long screenshot folder no longer makes `./camp` exit silently | | 🐛 | | | |
| Copier never deletes the owner's files; folder change clears old copies; project folders refused | | 🐛 | | 🔒 | |
| `shots/` in `.gitignore` and `.dockerignore`; `CAMP_SHOTS_DIR` never sent to Railway | | | | 🔒 | |
| Copier checks its PID is really a copier; stops when the container is gone | | 🐛 | | | |

`✅ 73 runs, 208 assertions, 0 failures, 0 errors, 0 skips ✅`

### 2026-12-09 — README for beginners; .env restarts keep the conversation

**Asked:** the README was busy. Open with GSD Camp, the 5 pillars and a "why" in John's words; real first steps for a beginner (template, git on a Mac); screen setup; community links. Then: getting kicked out of the camp after `.env` changes.

**Done:** README rewritten around a 6-step Mac Get started; template-first, public until GitHub is connected, so the clone works with no login; `/camp-status` flags a public repo with a developer-in-the-loop nudge, then offers to make it private (test-first). ngrok and Claude in Chrome drafted into `prerequisites.md`, then pulled: Chrome can't reach a container (native messaging), ngrok not yet working; both in `candidate-scope.md`. Every `.env` change now ends with Claude's restart line, and `./camp claude --continue` passes through.

**Approx. tokens:** ~200k

#### Changes

| Description | 🔧 | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| README opens with gsdcamp.ai, the 5 pillars slide and a quote; reference moved below | 🔧 | | ⚡ | | |
| Beginner Get started: Docker, Use this template (public first), Apple developer tools for git, clone, camp | 🔧 | | | | |
| README: Set up your screen (Raycast, iTerm2 split) and Community is your key | 🔧 | | | | |
| `/camp-status`: public repo is ❌, developer-in-the-loop talk, then make it private | 🔧 | | | 🔒 | |
| Claude gives a restart line after every `.env` change; `./camp claude --continue` works | 🔧 | 🐛 | | | |
| ngrok and Claude in Chrome pulled from `prerequisites.md` to candidates | | | | | ❌ |

`✅ 76 runs, 214 assertions, 0 failures, 0 errors, 0 skips ✅`
