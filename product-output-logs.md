# <App Name> — Product Log

> Maintained by Claude Code every session (`/review-and-document`).
> Two parts: what the system does **today**, and a dated log of what changed.

**Author:** [github.com/jcdavison](https://github.com/jcdavison) (GSD Camp Foundation App). Replace with your name when you fork.

---

## How This App Works

<!-- Present tense. Capabilities, not history. Updated every session, never reconstructed at the end. -->

A Rails 8 app. Users sign in by emailed magic link (no passwords): enter an email at
`/users/sign_in`, get a link, click it, stay signed in for 90 days. In development the email
lands in the local inbox at `/letter_opener`; in production it is sent by Mailgun.
There is no self-registration: users are created by seed or console.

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

| Description | ✨ | 🐛 | ⚡ | 🔒 | ❌ |
|---|:---:|:---:|:---:|:---:|:---:|
| One-command Docker dev environment (`./camp`) with Claude Code, Railway CLI, gh, psql | ✨ | | | | |
| Passwordless magic-link sign-in (Devise + devise-passwordless), no self-registration | ✨ | | | 🔒 | |
| Dev inbox at /letter_opener, Mailgun in production | ✨ | | | | |
| Single-DB Railway production: Solid Queue/Cache/Cable schemas load on first boot | ✨ | 🐛 | | | |
| Production is never seeded | | | | 🔒 | |
| Shared master.key and credentials removed; SECRET_KEY_BASE from env | | | | 🔒 | ❌ |
| Configurable host port (`APP_PORT`) | ✨ | | | | |
| Server-side product analytics (Ahoy), one event per signed-in request, prefetch off | ✨ | | | | |
| Honeybadger errors + Insights, server and browser; key from env only | ✨ | | | 🔒 | |
| Honeybadger MCP (hosted, read-only) for Claude | ✨ | | | | |
| GSD workflow: CLAUDE.md, scope/output/test/time templates, session commands, git-commit deny | ✨ | | | | |
