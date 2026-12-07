# GSD Camp Foundation App

[John Davison](https://x.com/jcdavison)'s Rails + Claude Code workflow in one folder.

> Agents are just well-structured background jobs that can do interpretive work with LLMs. Get the data model right first; the agents come easy.

If you have Docker, you have the whole thing:

```
git clone <this repo> my-app
cd my-app
./camp
```

The first run takes a few minutes (it builds the image and creates the database). After that it's seconds.

Docker is the only thing you install. Ruby 4, Rails 8.1, Postgres 17, Claude Code, the Railway CLI and the GitHub CLI all live in the camp: a virtual computer inside Docker. Your prompt turns into a green `camp:/app$` when you are in it.

## The commands

| | |
|---|---|
| `./camp enter` | enter the camp (plain `./camp` works too) |
| `./camp leave` | leave the camp, back to your computer (same as `exit`) |
| `./camp claude` | enter the camp and open Claude Code |
| `./camp server` | run the app at http://localhost:3000 |
| `./camp test` | run the test suite |
| `./camp reset` | wipe and rebuild the database (your code is untouched) |
| `./camp down` | stop everything |

Is port 3000 already in use? Open `.env` and set `APP_PORT=3001`.

## Editing `.env`

`./camp` creates `.env` from `seed/.env.seed` the first time you run it. Your project folder is shared between your computer and the camp, so you can edit `.env` two ways:

- **On your computer:** open `.env` in any editor (BBEdit, TextEdit, VS Code) and save.
- **In the camp:** run `nano .env`. Save with `Ctrl+O` then Enter, exit with `Ctrl+X`.

Changes take effect when you re-enter: type `exit` to leave the camp, then run `./camp` again.

Sign up with your own email at http://localhost:3000. The sign-in link arrives in your real inbox (Mailgun must be set up first: `./camp status`).

## Why Claude runs in the container

`./camp claude` runs Claude Code with permission prompts off. It can install, migrate and run anything it needs, and the only machine it can touch is the camp. The first time, it asks you to log in: open the link it prints and paste back the code.

## The workflow

Two files hold the work. You write the intent; Claude writes what it did.

- **`scope.md`**: what we intend to build. Write it down right the first time.
- **`product-output-logs.md`**: what Claude actually built, plus a present-tense "How This App Works."

Four commands run the work, and `/camp-help` is there when you're stuck. Claude handles git (branches, commits, merges) and asks before committing:

```
/camp-start-work      agree what to build, write it into scope.md, pick a branch
/camp-continue-work   back after a break: where we are, test status, next step
/camp-review-work     a careful senior-developer review of the work in progress
/camp-finish-work     update the logs, run the tests, then commit + merge (after your yes)
/camp-help "..."      stuck: search past answers, or post a public question (after your yes)
```

Forget something? `/camp-skills` prints a one-screen guide to all of it.

In between, Claude builds in layers (model → controller → view → background job → agent), tests first each time.

The other files:

- `CLAUDE.md`: **how** to build. Rails conventions, testing rules, and the "Avoid Until I Ask" list. Fill in Project Context and make that list yours.
- `needed-tests-log.md`: tests you still owe.
- `work-journal.md`: real hours per session (no estimates) and how you worked, especially the moments you steered Claude off a mistake (written by `/camp-finish-work`).

The test of whether you're documenting enough: **could an AI rebuild your last 6 months from `scope.md` and `product-output-logs.md` alone?**

## Mail

- **Development:** real email through Mailgun, same as production. Put `MAILGUN_API_KEY`, `MAILGUN_DOMAIN` and `MAIL_FROM` in `.env`. On a Mailgun sandbox, your email must be an authorized recipient (see `api_accounts.md`).
- **Tests:** mail is never sent; tests check `ActionMailer::Base.deliveries`.
- **Production:** Mailgun.

## Deploy to Railway

The `Dockerfile` (not `Dockerfile.dev`) is what Railway builds.

1. Sign up at railway.com, then log in from the camp: `./camp connect railway`. That's the only Railway step that's yours.
2. In Claude, run `/camp-deploy`. Claude creates (or links) the project, adds the Postgres database and the app service, then sets up what's missing, by name only, never showing a value:
   - `DATABASE_URL` pointing at your Postgres service
   - its own production `SECRET_KEY_BASE`, generated unseen (not your dev one)
   - `SOLID_QUEUE_IN_PUMA` = `1` (background jobs run inside the web process)
   - a Railway domain on port **80**: the app's address until launch
   - your keys from `.env`: `MAILGUN_API_KEY`, `MAILGUN_DOMAIN`, `MAIL_FROM`, `HONEYBADGER_API_KEY`
3. It deploys this computer's `main` with `railway up` and waits until the site answers (the first boot takes a minute or two). The entrypoint creates the database and loads the Solid Queue/Cache/Cable tables on first boot. Production is never seeded: open your app and sign up with your email.

Claude only adds what's missing; anything already on Railway (like `APP_HOST` for a custom domain) is never changed. Custom domain and launch steps: `prerequisites.md`.

## Observability

- **Ahoy** records one event per signed-in request, server-side. Ask it in SQL: who came back this week, which pages they use.
- **Honeybadger** catches errors and slow requests in the server and the browser. Set `HONEYBADGER_API_KEY` in Railway (and in `.env` if you want dev errors reported).
- **Honeybadger MCP:** Claude reads your production errors directly. In `./camp claude`, run `/mcp`, choose honeybadger, and log in once. Then "what broke in prod yesterday?" is a question you can ask. CLAUDE.md tells Claude to reproduce every prod error in a failing test before fixing it.

## Get a developer on day 0

This foundation keeps infrastructure simple, but infrastructure and operations are real work. A few hours from a professional developer at the start (to check your deploy, backups and secrets) is the professional move. Book a [vibe coding risk check](https://calendly.com/startuplandia/vibe-coding-risk-check) with Startuplandia.

## Using VS Code or Cursor?

"Reopen in Container" uses the same `compose.yml` (see `.devcontainer/`).

## License

[PolyForm Shield 1.0.0](LICENSE.md), licensed by Startuplandia LLC. Build whatever you want on this foundation and sell it; your changes are yours and you owe nothing back. The one thing you can't do is offer a product that competes with the foundation itself or with GSD Camp (a rival starter kit, course or camp built on it). The software comes as-is, with no warranty or liability.

Startuplandia® is a registered trademark of Startuplandia LLC (U.S. Reg. No. 6,360,114). GSD Camp is a trademark of Startuplandia LLC. The license doesn't grant any right to use those names or logos.
