# Candidate Scope

> Ideas and open questions that aren't decided yet. Nothing here gets built.
> When one is decided, it moves into `scope.md` as stories (via `/camp-start-work`) and is struck through here.

## Entering the camp kicks out open sessions — 2026-12-07

**Seen:** running `./camp enter` in a second window closed the first window's camp shell and its Claude session.

**Why:** `./camp` runs `docker compose up -d --build app` (`camp` `up()`). `.env` is loaded into the camp (`docker-compose.yml` `env_file`), so any `.env` change (or a pulled change to the camp's Docker files) makes Docker replace the running camp, ending every shell inside it.

**Option:** if the camp is already running, join it with `--no-recreate` and say plainly that changed settings apply after `./camp down`, then `./camp`. Trade-off: new `.env` values wait for a restart (name and email already don't).

**Open:** is that trade-off right for students, or should `./camp` restart only after asking?

## ~~Should Claude be blocked from `git push`?~~ — 2026-12-07

**Decided 2026-12-07:** no. The deny is removed. Claude pushes with the human's yes (`/camp-finish-work` step 10). Deploys stay `railway up`, so a push never deploys. Students clone the open-source template; `/camp-status` offers to make their own repo, private or public.

**Today:** `.claude/settings.json` denies `Bash(git push:*)`, so even "push it" fails and the human must type `! git push origin main`. CLAUDE.md separately says Claude never pushes unless asked.

**Why it exists:** how a pro developer works: pushing is theirs to do.

**Tension:** students don't know git and shouldn't have to type git commands (`working-principles.md`: Claude handles the computer science; every command is `./camp …`). The deny rule makes the rule in CLAUDE.md impossible to follow when they *do* ask.

**Options:**
- Remove the deny; rely on CLAUDE.md (push only when asked, or as part of `/camp-deploy` / a future `/camp-next` sync).
- Allow pushes only through a skill or a `./camp push` command, keep raw `git push` denied.
- Keep it for the pro (master builder) setup, drop it for student camps.
