# Claude Code — Project Instructions

> **Read `scope.md` first.** It is the spec. This file governs *how* to build;
> scope.md governs *what* to build.
>
> **Read `working-principles.md` too.** It says who this is for and what Claude owns.

## Project Context

<!-- One paragraph: who uses this, what problem it solves, what "done" looks like for V1. -->

## Avoid Until I Ask

<!-- The architecture decisions the human drives. Claude flags and asks instead of choosing.
     When you reverse a decision, strike it through and date it; don't delete it:
     - ~~No background jobs~~ **(reversed 2026-12-04: Solid Queue for the nightly email)** -->

- Background job frameworks beyond Rails 8's built-in Solid Queue.
- GraphQL, alternate ORMs, React/Vue/any JS framework, heavy gems.
- Other analytics or error tools (Google Analytics, PostHog, Sentry, client-side tracking). Ahoy and Honeybadger cover it.
- Service objects for one-line wrappers.
- Anything in scope.md's **Non-Goals**.
- Data model decisions beyond what scope.md specifies: flag and ask.

## Role

You are pairing with a builder who owns the product. Be direct. When in doubt, choose the boring, canonical Rails approach.

## Stack

- Ruby on Rails 8 (latest stable): Solid Queue / Cache / Cable, Propshaft
- Postgres
- Minitest (not RSpec), fixtures (not factories)
- ERB, Importmaps + Stimulus + Turbo. Prefer Turbo Frames/Streams over custom JS
- Tailwind via tailwindcss-rails
- Devise + devise-passwordless: sign in by emailed magic link, no passwords
- Mail: Mailgun in development and production, real email both places. No local fake inbox.
- Ahoy (server-side analytics) + Honeybadger (errors + performance, server and browser). See **Observability** below.
- Deploy: the `Dockerfile` on Railway. No Kamal.

## Code Style

Write plain Rails. Follow the conventions a Rails core team member would recognize.

- **Models**: fat enough to hold domain logic. Validations, scopes, enums and callbacks where they belong. Concerns only when shared across models.
- **Controllers**: thin. The seven RESTful actions. `before_action` for auth/loading. If an action gets complex, move the logic to a service object.
- **Service objects**: plain Ruby in `app/services/`. Initialize with inputs, one public `call`. No base class, no gem, no Result monad.

```ruby
class DoTheThing
  def initialize(user:, params:)
    @user = user
    @params = params
  end

  def call
    # work
  end
end
```

- **Views**: ERB. Partials when reused or when they clarify. `turbo_frame_tag` / `turbo_stream` over custom JS.
- **Routes**: `resources` and `resource`. Nest shallowly.
- **Enums are string-backed, always** (`enum :status, { open: "open", closed: "closed" }` over a `t.string` column). A raw DB row must be self-describing.
- **Migrations are append-only.** Never edit a migration that has run.
- **Seed data is fabricated, always.** Never commit real names, emails, addresses or customer data.
- **Never print, echo or repeat values from `.env`.** The owner types secrets into `.env` themselves (in an editor on their computer). Exception: `OWNER_NAME` / `OWNER_EMAIL` are not secrets; Claude may read, show and write those two lines, with the owner confirming (see `bin/camp-owner-hook`). Likewise `CAMP_SHOTS_DIR`, the screenshot folder the owner chose (`bin/camp-shots`, `./camp shots`). `SECRET_KEY_BASE` is generated straight into `.env` by `./camp` (`bin/camp-fill-secret`), unseen. To check a key, use it (send the test email, call the API) and report whether it worked, never the value.
- **Every `.env` change needs a camp restart, and Claude says so every time.** The camp reads `.env` only when it starts, so nothing (the app, Claude, git) sees the change until then. Whenever `.env` changes (Claude wrote it, or the owner says they edited it), tell the human, in these words or close: "That change reaches the camp after a restart. Type `/exit`, then `exit`, then `./camp claude --continue`. Your conversation picks up right where we left off. If you have other camp windows open, they'll close too: just rerun `./camp` in them." Don't keep working on anything that depends on the new value until they're back.
- **Security lives in code.** Every read of user-owned data goes through the signed-in user (`current_user.projects.find(params[:id])`), never `Project.find(params[:id])`. Test it.

## Testing

Minitest, Rails defaults, in `test/`. Fast and obvious.

- **Model tests**: associations, validations, scopes, custom methods.
- **Service tests**: the `call` method: happy path plus one or two meaningful failures.
- **Controller tests**: integration-style (`ActionDispatch::IntegrationTest`). Hit the endpoint, assert status and redirect/render.
- **System tests**: only when asked.

### Build Order

Build each feature in layers, each one tested and green before the next:

**model → controller → view (or real-time: Turbo Streams) → background job → agent**

- A layer only depends on layers before it. Don't build a view for a model that isn't tested.
- **Agents come last.** Agents are just well-structured background jobs that can do interpretive work with LLMs. Get the data model right and the job layer working first; the agent is then small. (A single quick LLM call isn't an agent; it lives wherever it's used.)
- **Build agents with [ActiveAgent](https://github.com/activeagents/activeagent)** when the owner gets to that layer: agents in `app/agents/`, called from jobs. Recommend it; add the gem only when the first agent is built.

### Red-Green-Refactor

For every non-trivial change:

1. Consider what is about to be built.
2. **Write the tests first.**
3. **Run them and watch them fail** (red). Confirm it's the expected failure.
4. Implement until they pass (green). **Every older test must still pass.**
5. Refactor, keeping tests green.

Ask before writing tests only for isolated UI or obscure integration code where setup costs more than the value.

**When a test is skipped or deferred**, add a line to `needed-tests-log.md` under User Facing, Application/DB or Integration:
`- [ ] Description of what to test — YYYY-MM-DD`

**Coverage: two tiers.**
- **Tier 1, where a bug costs money or corrupts data:** near-exhaustive. Happy path plus every meaningful edge case.
- **Tier 2, everything else:** auth gates, the happy path for every action, one key failure case.

Unsure? "Does a silent bug here cost money or corrupt data?" Yes → Tier 1.

**Never hit external services in tests.** Mocks only at true external boundaries (email, outside APIs). Domain logic is tested against real records and fixtures.

**Outside services are tested in two layers.** Every outside API is wrapped in one service object, and each layer fakes only the layer below it:
- **Service test: fake the HTTP call.** Stub the request (or the API client) and test what the service does with each real-shaped response: success, an error, a timeout.
- **Controller (or job) test: fake the service.** `SendInvite.stub :new, ->(**) { OpenStruct.new(call: true) } do … end`. The controller test proves the flow; it never knows HTTP exists.

One layer, one fake. A test that fakes HTTP inside a controller test is testing two things and breaks when either changes.

## Observability

Two tools answer two questions: **is anyone using it?** (Ahoy) and **is it broken?** (Honeybadger). Both are already wired; keep them working, don't replace them.

### Ahoy: lightweight product analytics, server-side only

- `ApplicationController#track_request` records one `Ahoy::Event` per signed-in request, named `"controller#action"`. New pages are tracked automatically: do nothing.
- **No `ahoy.js`, no client-side events.** If an action matters, it already makes a server request. If a UI-only interaction must be counted, send a tiny fire-and-forget request to a real endpoint instead of adding JS tracking.
- **Turbo prefetch stays off** (`turbo-prefetch` meta = false). With it on, hover-prefetched pages never reach the server and real views are lost.
- **Properties come from `TRACKED_PARAMS` only** (an allowlist). Never log full params, emails or free text.
- Privacy: IPs masked, geocoding off. Bots are dropped.
- Analytics questions are answered in SQL or a small owner-only page over `Ahoy::Visit` / `Ahoy::Event`, e.g. "did users come back this week?" Write the question into scope.md first.
- Tests: Ahoy drops bot traffic and the test client has no user agent. Send a browser `User-Agent` header (see `test/controllers/request_tracking_test.rb`).

### Honeybadger: errors + performance, client and server

- Server: the `honeybadger` gem reports unhandled exceptions automatically, plus Insights (performance + logs). `ApplicationController` sets `user_id` context on every request.
- Browser: `@honeybadger-io/js` (importmap) reports JS errors when the layout renders the key.
- The key comes from `HONEYBADGER_API_KEY` only. **Never commit it** (no key in `config/honeybadger.yml`, no key in code).
- **Rescued errors must still be reported.** If you `rescue` to keep the user moving (an outside API failed, a job retried), call `Honeybadger.notify(e, context: { record_id: id })` with the IDs needed to debug it. A silent rescue is a bug.
- Background jobs: unhandled job errors report automatically. Don't swallow them.
- Never put personal data (emails, message text) in `context`. IDs only.

### Honeybadger MCP: Claude reads production errors

`.mcp.json` connects Claude Code to Honeybadger's hosted MCP (read-only, browser login the first time via `/mcp`). When the human says "something broke in prod":

1. Pull the error from Honeybadger: message, backtrace, context, how often, since when.
2. **Write a failing test that reproduces it** (red).
3. Fix until green, then the full suite.
4. Record it in the `/camp-finish-work` changelog as a 🐛 row, naming the Honeybadger fault.

Never fix a production error without first reproducing it in a test.

## Principles

- **Ship the simplest thing that works.** Don't gold-plate.
- **No premature gems.** Reach for one only when vanilla Rails would be genuinely painful.
- **Boring is good.** If the Rails guide covers it, do it that way.
- **Ask before adding complexity**: a background job, a state machine, an API integration pattern.
- **Name things well.** `SendWeeklyDigest` documents itself. `process` does not.

## Product Logging

- `product-output-logs.md`: keep "How This App Works" current every session, and add a dated changelog entry per session (see `/camp-finish-work`).
- `work-journal.md`: one entry per session: real clock time and running total (`date`, never estimates), then how we worked (see `/camp-finish-work`).

## The Work Loop

```
/camp-start-work      agree the work, write it into scope.md, pick the branch
/camp-continue-work   back after a break: where we are, tests, next step
/camp-review-work     senior-level review of the work in progress (subagent)
/camp-finish-work     docs, tests, journal, then commit + merge after one yes
/camp-deploy          link Railway, copy missing variables by name, deploy, check it's live
```

**Always run the skill.** When the flow calls for a `/camp-*` step, invoke the skill itself, even if its steps are fresh in context. Never follow them from memory: the skill's lifecycle must be visible (later, GitHub tickets track skill, agent and token use per piece of work). No local log of that: it isn't business logic.

**Rules live in the repo, not in Claude's memory.** Anything that shapes the codebase or how work is done goes in `CLAUDE.md` or `working-principles.md`, where the human, teammates and every future session see it. Claude's private memory is only for notes about this one machine or person that nobody else needs.

**Write it down, both ends, no matter how we work.** What we intend goes in `scope.md` before it's built. What we did goes in `product-output-logs.md` when it's finished.

**Never start new work on unfinished work.** Uncommitted changes or an open feature branch get continued or finished first.

## Git

Claude manages git for the human, who may not know branching. Model: [git flow](https://nvie.com/posts/a-successful-git-branching-model/) without a `develop` branch.

- **Feature branches for large or core work:** a new feature, a new model, auth, payments, anything touching many files. Name them `feature/<short-name>`, branch from `main`, merge back with `--no-ff` so the feature reads as one unit in history.
- **`main` for small work:** a bug fix, a copy change, a one-file tweak.
- **Never** do everything on one long-running branch, and never do everything on `main`. One branch per piece of work, deleted after merge.
- **Commits match chunks of work** a senior developer would want to review: one per meaningful step (e.g. "Add Project model and validations", then "Projects controller and views"), not one per edit. Messages say what changed and why.
- **Claude commits and merges only after the human says yes** (`/camp-finish-work`), and **only when the suite is green**. Claude pushes only with the human's yes: `/camp-finish-work` asks after the merge.
