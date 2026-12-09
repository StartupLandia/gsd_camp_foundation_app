# <App Name> — Scope

> The authoritative spec: **what** we build. CLAUDE.md is **how**.
> Write it down right the first time. Once you've told the system your dream build,
> you won't have the time, energy or memory to tell it again.
> The test: could an AI rebuild this app from this file + product-output-logs.md alone?

---

## Context & Motivation

<!-- Why this exists. The problem, who has it, what it costs them today. -->

## Personas

<!-- Who uses it. One line each. -->
- **Owner**:
- **User**:

## Domain Model at a Glance

<!-- The nouns and how they relate. Plain English is fine:
     - A User has many Projects. A Project has many Tasks. -->

## Non-Goals (explicitly NOT building)

<!-- As important as the goals. This is what keeps Claude from inventing scope. -->
-

## Build Layers

> Order of delivery. Finish L1 before L2. `/camp-start-work` enforces this.

- **L1**: the foundation that must be trustworthy before real data flows
- **L2**: the features people use daily
- **L3**: the nice-to-haves

## Swarm Rules (for parallel agents)

> Shared invariants every agent honors. When a rule and local convenience disagree, the rule wins.

1. Build the foundation before fanning out.
2. Every read of user-owned data goes through the signed-in user.

---

## Feature Area — Sign in `[L1]`

- [x] As a user, I sign in by entering my email and clicking the link I'm sent `[P0]`
- [x] As a new user, I sign up with the same form: an unknown email gets an account and a link `[P0]`
- [x] As a user, I stay signed in for 90 days `[P0]`
- [x] As a user, I can sign out `[P0]`

## Feature Area — Observability `[L1]`

- [x] As the owner, every signed-in page view is recorded as an Ahoy event, so I can see who comes back `[P0]`
- [x] As the owner, server and browser errors reach Honeybadger with the user ID attached `[P0]`
- [x] As the builder, Claude can read production errors through the Honeybadger MCP `[P0]`
- [ ] As the owner, I write down the 2-3 questions analytics must answer (e.g. "do users return weekly?") `[P1]`

## Feature Area — Deploy `[L1]`

- [x] As the builder, `/camp-deploy` links this app to its Railway project before anything is sent there, so variables never go to the wrong place or nowhere `[P0]`
- [x] As the builder, `/camp-deploy` lists `.env` variables missing on Railway by name only, and copies them after one yes, so production has every key without me seeing or pasting values `[P0]`
- [x] As the builder, `/camp-deploy` deploys and checks the live site answers, so I know the deploy actually worked `[P0]`
- [x] As the builder, `/camp-status` points to `/camp-deploy` for deploy steps, and `api_accounts.md` explains Honeybadger setup, so the rules live in one place `[P1]`
- [x] As the builder, `prerequisites.md` lists what must exist to build, deploy (pre-launch, on the Railway address) and launch (Cloudflare domain, `APP_HOST`, Mailgun off sandbox) `[P1]`

- [x] As a student who isn't a developer, `/camp-deploy` creates the Railway project, database and app service for me, so my only browser step is signing up for Railway `[P0]`
- [x] As the builder, `/camp-deploy` waits for the new version to actually answer (up to ~2 minutes after Railway says it's deployed) before calling it live or broken `[P1]`

## Feature Area — Camp flow `[L1]`

- [ ] As a student, I type `/camp-next` and Claude does the right thing: setup gaps, unfinished work, finishing, or the next story, so I never pick between commands `[P1]`
- [ ] As a student, every camp work command first compares my copy with GitHub and says it plainly (behind: gets the newer work; ahead: offers to send mine), so I never have to know to ask about git `[P1]`
- [x] As a student, `/camp-finish-work` asks "Commit?" on `main` and "Commit and merge?" only on a feature branch, so I'm never asked about a merge that isn't happening `[P2]`
- [x] As a student inside the camp, `./camp` messages always tell me what to do next: `./camp exit` leaves like `./camp leave`, an unknown command lists the real ones, and "runs on your computer" only appears for commands that do (`reset`, `down`) `[P1]`

## Feature Area — The camp `[L1]`

- [x] As a student, after `./camp` sets up or resets my database, background jobs, caching and live updates work right away, without starting the server first `[P0]`
- [x] As an owner, whenever `.env` changes, Claude tells me to restart the camp (`/exit`, `exit`, `./camp claude --continue`), and my conversation picks up where it left off `[P0]`
- [x] As an owner, `./camp claude --continue` (and any other Claude flag) passes through to Claude in the camp `[P1]`

## Feature Area — Screenshots `[L1]`

- [x] As an owner, the first time `./camp` runs it asks which folder my screenshots are saved to (the one macOS already uses, a new `~/Screenshots`, a path I type such as my Dropbox folder, or none), and says plainly what Claude will be able to see, so nothing on my computer is shared without my yes `[P0]`
- [x] As an owner, my choice is saved as `CAMP_SHOTS_DIR` in `.env`, and while the camp runs my 10 newest screenshots are copied into `shots/copied/` within a few seconds, so Claude sees only those copies, never the folder, and Dropbox/iCloud folders work `[P0]`
- [x] As an owner, `./camp shots` lets me change or turn off that folder later, and `./camp` tells me plainly if the folder has gone missing instead of failing `[P1]`
- [x] As an owner, I type `/camp-shot` (or `/camp-shot 2`, or `/camp-shot why is this button gray?`) and Claude reads my newest screenshot(s), warning me if the newest one is old, so I can show Claude what I see `[P0]`
- [x] As an owner who chose no folder, screenshots I save into `shots/` in my project work the same way, and `shots/` is never committed `[P2]`

## Feature Area — Owners and the template `[L1]`

- [x] As the master builder, the repo's instructions call the person building their app the **owner** (the camp is a three-hour event, not who they are), so Claude treats them as the founder they are every day after `[P1]`
- [x] As an owner who cloned the template, `/camp-status` knows `origin` is the template (`StartupLandia/gsd_camp_foundation_app`), not my repo, even if I was given write access to it, and offers to create my own `[P0]`
- [x] As an owner, when Claude creates my repo it asks once: under my name or one of my GitHub organizations, private or public `[P1]`
- [x] As the master builder, my copy (admin on the template) still pushes to the template `[P0]`
- [x] As an owner, `/camp-status` flags my repo while it's public, asks whether a developer has looked at my app yet (vibe coding risk check), then offers to make it private; the template itself stays public `[P0]`

## Feature Area — License `[L1]`

- [x] As the master builder, the template is licensed under PolyForm Shield 1.0.0 by Startuplandia LLC, so owners can build and sell anything on it and owe nothing back, but no one can resell the template or run a rival camp on it `[P0]`
- [x] As the master builder, the README says the GSD Camp and Startuplandia names aren't licensed, so rebranded copies can't pass as mine `[P1]`

## Feature Area — Asking for help `[L1]`

- [x] As an owner, I type `/camp-help <my question in any words>` and Claude first searches the template's public Q&A for an answer, so repeat questions get answered without waiting `[P1]`
- [ ] As an owner, if there's no answer, Claude drafts a clear public question with the useful context (what I was doing, the error, `/camp-status` results) and nothing private (no `.env` values, names, emails or details of my app), shows it to me, and posts it to the template's GitHub Discussions (Q&A) only after my yes, with my existing GitHub login `[P1]`
- [ ] As the master builder, every question lands as a public, answerable Q&A thread on `StartupLandia/gsd_camp_foundation_app`, so answers become breadcrumbs for the next owner and for LLMs, and I get GitHub's normal notifications (no new channel) `[P1]`

## Feature Area — README and onboarding `[L1]`

- [x] As a newcomer, the README opens with what GSD Camp is (gsdcamp.ai), the 5 pillars, and why in John's words, not a wall of reference `[P1]`
- [x] As a beginner on a Mac, Get started takes me from nothing to Claude: Docker, **Use this template** (public for now), git via Apple's developer tools, clone, `./camp`, `./camp claude` `[P0]`
- [x] As an owner, the README tells me to tile windows (Raycast) and split my terminal (iTerm2 `⌘ D`), so I can watch Claude, the server and the app at once `[P1]`
- [x] As an owner, the README points me to the community: GSD Camp workshops and a day-0 developer risk check `[P1]`

## Feature Area — <Name> `[L1]`

- [ ] As a <persona>, I can <do the thing> so that <outcome> `[P0]`

---

## Amendments

<!-- Changed your mind? Don't rewrite history. Strike it through above and date it here:
     - 2026-12-04: ~~single role~~ → two roles (owner, user). Found when... -->
- 2026-12-05: ~~sign-in only, owner creates users~~ → one form signs in or signs up. Students' first deploy needs self sign-up.
- 2026-12-07: ~~deploy from the GitHub repo; student creates the Railway project and services in the browser~~ → `railway up` from a clean `main` by default, and Claude creates the project and services. Found on the first live deploy: simpler for non-developers, no GitHub permissions on Railway.
- 2026-12-07: ~~"student"~~ → **owner** (the person whose app it is) and **master builder** (maintains the template). Students exist only during the three-hour camp. Earlier stories keep their wording.
- 2026-12-08: ~~mount the screenshot folder into the camp, read-only~~ → `./camp` copies the 10 newest into `shots/`. Found on the first try: macOS won't let Docker mount Dropbox/iCloud/Google Drive folders, and a failed mount stops the camp from starting.
- 2026-12-09: ~~owner's repo private from the start~~ → **Use this template**, public at first, private once GitHub is connected in the camp. Found writing the beginner steps: a Mac with no GitHub login can only clone public repos.
- 2026-12-09: ~~`./camp` should avoid restarting a camp someone is in~~ → it still restarts on a `.env` change; Claude and the README say restart and `--continue` instead. No refusal.
