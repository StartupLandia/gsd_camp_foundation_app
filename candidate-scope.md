# Candidate Scope

> Ideas and open questions that aren't decided yet. Nothing here gets built.
> When one is decided, it moves into `scope.md` as stories (via `/camp-start-work`) and is struck through here.

## ~~Entering the camp kicks out open sessions~~ — 2026-12-07

**Decided 2026-12-09:** keep the restart, no refusal. Every `.env` change is followed by Claude's restart line, and `./camp claude --continue` brings the conversation back. The README warns that other camp windows close too.

**Seen:** running `./camp enter` in a second window closed the first window's camp shell and its Claude session.

**Why:** `./camp` runs `docker compose up -d --build app` (`camp` `up()`). `.env` is loaded into the camp (`docker-compose.yml` `env_file`), so any `.env` change (or a pulled change to the camp's Docker files) makes Docker replace the running camp, ending every shell inside it.

**Option:** if the camp is already running, join it with `--no-recreate` and say plainly that changed settings apply after `./camp down`, then `./camp`. Trade-off: new `.env` values wait for a restart (name and email already don't).

**Open:** is that trade-off right for owners, or should `./camp` restart only after asking?

## ~~Should Claude be blocked from `git push`?~~ — 2026-12-07

**Decided 2026-12-07:** no. The deny is removed. Claude pushes with the human's yes (`/camp-finish-work` step 10). Deploys stay `railway up`, so a push never deploys. Owners clone the open-source template; `/camp-status` offers to make their own repo, private or public.

**Today:** `.claude/settings.json` denies `Bash(git push:*)`, so even "push it" fails and the human must type `! git push origin main`. CLAUDE.md separately says Claude never pushes unless asked.

**Why it exists:** how a pro developer works: pushing is theirs to do.

**Tension:** owners don't know git and shouldn't have to type git commands (`working-principles.md`: Claude handles the computer science; every command is `./camp …`). The deny rule makes the rule in CLAUDE.md impossible to follow when they *do* ask.

**Options:**
- Remove the deny; rely on CLAUDE.md (push only when asked, or as part of `/camp-deploy` / a future `/camp-next` sync).
- Allow pushes only through a skill or a `./camp push` command, keep raw `git push` denied.
- Keep it for the pro (master builder) setup, drop it for owners.

## ngrok: share the app running on the owner's computer — 2026-12-09

**Want:** a public address (`https://my-app.ngrok.app`) for feedback while building, phone testing, webhooks.

**Known:** the camp reaches the internet and ngrok ships a linux-arm64 build, so it should run inside the camp (`./camp share`, token in `.env`). Rails needs the ngrok host allowed in development, and sign-in links must point at it.

**Open:** the owner's first hand test didn't work; not yet diagnosed. Pulled from `prerequisites.md` until it does.

## Claude in Chrome — 2026-12-09

**Want:** Claude clicks through the app and reads the console itself.

**Known:** the extension talks to Claude Code through Chrome native messaging, on the same machine (code.claude.com/docs/en/chrome). `./camp claude` runs in a container, so it can't drive it.

**Options:** Claude Code on the Mac for browser work only; or a headless browser MCP (e.g. chrome-devtools) inside the camp.
