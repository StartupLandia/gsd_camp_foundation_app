# GSD Camp Foundation App

**The open source build kit from [GSD Camp](https://gsdcamp.ai).** A Rails + Claude Code workflow in one folder, built by [John Davison](https://x.com/jcdavison) from 15 years of shipping software: 20% Claude harness, 80% long-established engineering practice.

You tell Claude **what** you need. The kit tells Claude **how** to work. Your machine builds it.

![The 5 pillars: first-principles CLAUDE.md, input/output/time logs, /camp-skills, red-green-refactor, build order](docs/images/five-pillars.png)

## Why

> This is how I build, and how I coach founders to build. It's efficient and proven. You talk about what you need; Claude and I have already agreed on the architecture and the process. Used well, GSD Camp saves you hundreds of hours, months of time, and buckets of pain, tears and frustration.
>
> — John Davison

Every piece of work starts in `scope.md` (what we intend) and ends in `product-output-logs.md` (what was built). The test: **could an AI rebuild your last 6 months from those two files alone?**

## Get started

These steps are for a Mac. You'll type commands into **Terminal** (press `⌘ Space`, type `Terminal`, press Enter; once you're set up, switch to iTerm2, see [Set up your screen](#set-up-your-screen)). Paste each line, press Enter, and wait for it to finish before the next.

**1. Install Docker Desktop.** Download it from [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/) (pick **Apple Silicon** if your Mac is from 2021 or later, otherwise **Intel**; not sure? Apple menu → **About This Mac** → **Chip**). Drag it to Applications and open it. You can skip signing in to Docker. Wait until the whale icon in your menu bar stops animating. Ruby, Rails, Postgres and Claude Code all live inside Docker; the only other thing your Mac needs is git (step 3).

**2. Make your own copy of the [GSD Camp foundation kit](https://github.com/StartupLandia/gsd_camp_foundation_app) on GitHub.** Sign in to [github.com](https://github.com) (a free account is fine), open the kit, click **Use this template** → **Create a new repository**, name it well (it will be around a long time), leave it **Public** for now, and click **Create repository**. This is your app's home from now on.

![On the kit's GitHub page, click Use this template, then Create a new repository](docs/images/use-this-template.png)

Why public? Your Mac can't log in to GitHub yet, so it can only download public repos. Your keys live in `.env`, which is never committed. Once you're set up (step 6), make it private: on your repo's GitHub page, **Settings** → scroll to **Danger Zone** → **Change visibility** → **Private**.

**3. Check that you have git**, the tool that downloads your repo. In Terminal:

```
git --version
```

- It prints something like `git version 2.39.5 (Apple Git-154)`: you have it. On to step 4.
- A window pops up saying *The "git" command requires the command line developer tools*: click **Install** (not "Get Xcode"; you don't need Xcode), then **Agree**. It downloads Apple's developer tools, which takes 5 to 20 minutes. When it says it's done, run `git --version` again and you'll see the version line.

**4. Download your repo.** On your new repo's GitHub page, click the green **Code** button, stay on the **HTTPS** tab, and click the copy icon next to the address. It looks like `https://github.com/YOUR-GITHUB-NAME/YOUR-REPO.git`.

In Terminal, run these three lines one at a time. On the middle one, type `git clone ` (with a space) and paste your address with `⌘ V`. On the last, use your repo's name.

```
cd ~
git clone https://github.com/YOUR-GITHUB-NAME/YOUR-REPO.git
cd YOUR-REPO
```

`cd ~` goes to your home folder (in Finder: **Go** → **Home**), so your project lives at `~/YOUR-REPO`. From now on, open Terminal and type `cd ~/YOUR-REPO` before any `./camp` command.

**5. Enter the camp.**

```
./camp
```

The first run takes a few minutes (it builds everything and creates the database). After that it's seconds. When your prompt turns into a green `camp:/app$`, you're inside the camp: a small Linux computer running in Docker, with Ruby, Rails, Postgres, Claude Code, and the Railway and GitHub tools ready.

**6. Start Claude.** Type `exit` to leave, then:

```
./camp claude
```

The first time, Claude asks you to log in (you need a Claude Pro or Max plan): open the link it prints and paste back the code. Then type `/camp-status` and Claude walks you through what's left to set up (your name, email keys, GitHub). When GitHub is connected, make your repo private (see step 2).

**7. You're ready when** entering the camp shows **✅ Camp ready.** and every line above it is ✅ (Honeybadger is optional). That's every account, key and login working: you can build, test and deploy.

![Inside the camp: every setup check green, then Camp ready](docs/images/camp-ready.png)

Something still ❌? In Claude, run `/camp-status` and it works through each one with you.

New to the terminal? Read [`unix_foundations.md`](unix_foundations.md) first. Stuck at any step? Run `/camp-help` in Claude.

## Set up your screen

Do this. Students skip it, and it's one of the biggest things slowing them down. Building means watching several things at once: Claude, the server, the app in your browser. Flipping between overlapping windows is slow, makes reading harder, and wears you out by mid-afternoon. Tile them instead.

- **Tile your windows with [Raycast](https://www.raycast.com)** (free). Its Window Management commands snap any window to the left or right half, a third, or full screen. Give them hotkeys in Raycast Settings → Extensions → Window Management (for example `⌃⌥←` / `⌃⌥→` for left and right halves). The standard layout: browser on one side, terminal on the other.
- **Split your terminal with [iTerm2](https://iterm2.com)** (free). `⌘ D` splits the window into two columns side by side; `⌘ ⇧ D` splits it top and bottom; `⌘ [` / `⌘ ]` moves between them. Run `./camp server` in one column and `./camp claude` in the other. Each new pane starts in your home folder, so `cd ~/YOUR-REPO` first.

## Everyday commands

Run these in Terminal from your project folder.

| | |
|---|---|
| `./camp` | enter the camp |
| `./camp claude` | enter the camp and open Claude Code |
| `./camp server` | run the app at http://localhost:3000 |
| `./camp test` | run the test suite |
| `./camp reset` | wipe and rebuild the database (your code is untouched) |
| `./camp down` | stop everything |
| `exit` | leave the camp, back to your Mac |

## Working with Claude

Inside Claude, five commands run the work. Claude handles git (branches, commits, merges) and asks before committing.

```
/camp-start-work      agree what to build, write it into scope.md, pick a branch
/camp-continue-work   back after a break: where we are, test status, next step
/camp-review-work     a careful senior-developer review of the work in progress
/camp-finish-work     update the logs, run the tests, then commit + merge (after your yes)
/camp-deploy          put the app live on Railway
/camp-help "..."      stuck: search past answers, or post a question
```

Forget something? `/camp-skills` prints a one-screen guide.

The files that hold the work:

- `scope.md`: what we intend to build.
- `product-output-logs.md`: what Claude built, plus a current "How This App Works."
- `CLAUDE.md`: **how** to build. Fill in Project Context and make the "Avoid Until I Ask" list yours.
- `work-journal.md`: real hours per session and how you worked.
- `needed-tests-log.md`: tests you still owe.

## Community is your key

- **[Attend a GSD Camp workshop](https://luma.com/startuplandia).** Build alongside other founders, with [@jcdavison](https://x.com/jcdavison) in the room.
- **Get a developer on day 0.** A few hours from a professional at the start (deploy, backups, secrets) is the professional move. Book a [vibe coding risk check](https://calendly.com/startuplandia/vibe-coding-risk-check) with [@jcdavison](https://x.com/jcdavison) at [Startuplandia](https://startuplandia.io).

---

## Reference

### `.env` and your keys

`./camp` creates `.env` the first time. Your project folder is shared between your Mac and the camp, so edit `.env` in any editor on your Mac, or `nano .env` in the camp. Port 3000 taken? Set `APP_PORT=3001` there.

**After any change to `.env`, restart the camp.** It reads `.env` only when it starts. In Claude, type `/exit`, then `exit`, then:

```
./camp claude --continue
```

`--continue` reopens your last conversation, so you lose nothing. Restarting also closes any other camp windows; rerun `./camp` in those.

### Mail

Sign-in is by emailed link, sent through Mailgun in development and production (never in tests). Put `MAILGUN_API_KEY`, `MAILGUN_DOMAIN` and `MAIL_FROM` in `.env`. On a Mailgun sandbox your email must be an authorized recipient (see `api_accounts.md`).

### Deploy to Railway

Sign up at railway.com, run `./camp connect railway`, then `/camp-deploy` in Claude. Claude creates the project and database, copies over missing settings by name (never showing a value), deploys, and waits until the site answers. Custom domain and launch steps: `prerequisites.md`.

### Observability

- **Ahoy** records one event per signed-in request, server-side. Ask it in SQL who came back this week.
- **Honeybadger** catches errors and slow requests. Set `HONEYBADGER_API_KEY` in Railway. In Claude, `/mcp` → honeybadger lets Claude read production errors; it reproduces each one in a failing test before fixing it.

### Why Claude runs in the container

`./camp claude` runs with permission prompts off, so it can install, migrate and run what it needs. The only machine it can touch is the camp.

### VS Code or Cursor

"Reopen in Container" uses the same `compose.yml` (see `.devcontainer/`).

## License

[PolyForm Shield 1.0.0](LICENSE.md), licensed by Startuplandia LLC. Build whatever you want on this foundation and sell it; your changes are yours and you owe nothing back. The one thing you can't do is offer a product that competes with the foundation itself or with GSD Camp (a rival starter kit, course or camp built on it). The software comes as-is, with no warranty or liability.

Startuplandia® is a registered trademark of Startuplandia LLC (U.S. Reg. No. 6,360,114). GSD Camp is a trademark of Startuplandia LLC. The license doesn't grant any right to use those names or logos.
