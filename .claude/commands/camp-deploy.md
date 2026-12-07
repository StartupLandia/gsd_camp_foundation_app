Put the app live on Railway. Plain language throughout: the human may not be a developer (see `working-principles.md`). **Claude drives:** creating the Railway project, services, variables and domain is Claude's job (**Claude handles the computer science**). The student's only Railway step is having an account and logging in.

Typing `/camp-deploy` is the human asking to deploy.

Read Railway's JSON with Ruby (`… | ruby -rjson -e '…'`). The camp has no `jq`.

1. **Ready to ship?** Run `bin/camp-status`. Stop and hand over to `/camp-status` if **Railway authenticated** or **Required env vars set** is ❌. Also stop if there's unfinished work (uncommitted changes, or not on `main`): live is what's on `main`, so suggest `/camp-finish-work` first.

2. **Project, linked.** Run `railway status`.
   - Linked already: go on.
   - Not linked: `railway list`. If the human names a project (or gives its ID), `railway link --project <id>`. If there is none, ask once for a name (suggest the app's folder name) and create it: `railway init --name <name>`.
   - **Nothing is sent to Railway until it's linked.**

3. **Services.** Read `railway status --json` and list services by name (an empty project has none: that's normal).
   - **Database:** no Postgres service → `railway add --database postgres`. Note its exact name (usually `Postgres`).
   - **App:** no app service → `railway add --service <app-name>` (e.g. `<project>-app`). Then `railway service <app-name>` so every later command targets it.

4. **Wiring** (add only what's **missing** on the app service; names from `railway variables --json | ruby -rjson -e 'puts JSON.parse(STDIN.read).keys'`):
   - `DATABASE_URL` → `railway variables --skip-deploys --set 'DATABASE_URL=${{<PostgresName>.DATABASE_URL}}' >/dev/null 2>&1` (single quotes). Never copied from `.env`.
   - `SOLID_QUEUE_IN_PUMA` → `1`.
   - `SECRET_KEY_BASE` → production's own, unseen: `railway variables --skip-deploys --set "SECRET_KEY_BASE=$(bin/rails secret 2>/dev/null)" >/dev/null 2>&1`. Never dev's.
   - **Domain:** magic links use `APP_HOST` if set, else `RAILWAY_PUBLIC_DOMAIN`, else `example.com` (`config/environments/production.rb`), which silently breaks sign-in. No `RAILWAY_PUBLIC_DOMAIN` and no custom domain → `railway domain --port 80` (the `Dockerfile` serves on 80). Pre-launch the `*.up.railway.app` address is the app's address: don't ask about custom domains. Cloudflare and `APP_HOST` are launch items (`prerequisites.md`).

5. **Keys, by name only.**
   - Local names **with a value**: `grep -E '^(export )?[A-Z_][A-Z0-9_]*=.+' .env | sed -E 's/^export //; s/=.*//'`. Blank lines are never copied.
   - Never copy: `APP_PORT`, `DATABASE_URL`, `SOLID_QUEUE_IN_PUMA`, `SECRET_KEY_BASE` (step 4 owns those), `OWNER_NAME`, `OWNER_EMAIL` (dev only).
   - Show the missing names, one line each, and ask once: "Copy these to Railway?" (A first deploy the human already said yes to counts.) Copy each by reading only its line, never loading `.env` into the shell, all output discarded:
     `v=$(grep -m1 -E '^(export )?NAME=' .env | cut -d= -f2- | sed -E 's/^"(.*)"$/\1/; s/^'"'"'(.*)'"'"'$/\1/'); railway variables --skip-deploys --set "NAME=$v" >/dev/null 2>&1 && echo "NAME copied" || echo "NAME failed"`
   - Report the names copied. Never values.

6. **Deploy.** Default: `railway up --detach` from clean `main`. Exception: if the app service already builds from a GitHub repo (its `source` in `railway status --json`), `git push origin main` is the deploy; if that pushes nothing but steps 4–5 changed anything, `railway redeploy --yes`. Never both.

7. **Check it's live.**
   - Wait for the **new** deployment: poll the app service's `latestDeployment.status` in `railway status --json` every ~15s, up to ~10 minutes, until SUCCESS, FAILED or CRASHED.
   - SUCCESS isn't "answering" yet: the first boot sets up the database. Then retry `curl -sS -o /dev/null -w '%{http_code}' https://<domain>/up` every ~10s for up to ~2 minutes. A 502 in that window is normal.
   - 200 → live. FAILED, CRASHED, or no 200 after 2 minutes: `timeout 20 railway logs --deployment 2>&1 | tail -50` (logs stream forever without a limit), say in one sentence what broke, and offer to fix it (a production error gets a failing test first, per CLAUDE.md).

8. **Report** in two or three lines: the live link, that errors reach Honeybadger (if its key is on Railway), and on a first deploy: "Production has no users: open the link and sign up with your email."

Rules:
- **Add, never overwrite.** Claude only creates what Railway is missing. A variable, service or domain Railway already has (`APP_HOST`, a custom domain, `DATABASE_URL`, any key) is the student's: never change or remove it, even if `.env` differs. If one looks wrong (empty, say), say so and ask; change it only on an explicit yes for that one name.
- **Never print, echo or repeat a value from `.env` or Railway.** Names and outcomes only. Never `. ./.env` or `source .env`. `railway variables` only to list names (via Ruby, keys only) or `--set … >/dev/null 2>&1`.
- Every command for the human is `! ./camp …` (e.g. `! ./camp connect railway` if Railway's login expired).
- One question at a time, last thing in the reply.
