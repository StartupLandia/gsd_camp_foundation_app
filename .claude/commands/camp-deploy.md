Put the app live on Railway. Plain language throughout: the human may not be a developer (see `working-principles.md`). Linking Railway and copying variables are Claude's job (**Claude handles the computer science**).

Typing `/camp-deploy` is the human asking to deploy, pushing to GitHub included.

1. **Ready to ship?** Run `bin/camp-status`. Stop and hand over to `/camp-status` if **Railway authenticated** or **Required env vars set** is ❌ (**GitHub … can push** matters only for the GitHub path in step 5). Also stop if there's unfinished work (uncommitted changes, or not on `main`): live is what's on `main`, so suggest `/camp-finish-work` first.

2. **Link first.** Run `railway status`. If it says no linked project, run `railway link` and help the human pick this app's project and service. **Nothing is sent to Railway until it's linked.** If they have no Railway project yet, stop: creating it needs their browser. Walk them through README **Deploy to Railway** step 1 (new project, add Postgres, add this GitHub repo as a service), then link. Never `railway init`: it makes an empty project with no service.

3. **Wiring Railway owns.** Read `railway status --json` once and check each; add only what's **missing**, after one yes:
   - **Database:** find the Postgres service and its exact name in that JSON (add one with `railway add --database postgres` if none). If the app service has no `DATABASE_URL`, set the reference with that name: `railway variables --skip-deploys --set 'DATABASE_URL=${{<PostgresName>.DATABASE_URL}}'` (single quotes). Never copy it from `.env`.
   - **Domain:** magic links use `APP_HOST` if set, else `RAILWAY_PUBLIC_DOMAIN`, else `example.com` (`config/environments/production.rb`), which silently breaks sign-in. If the service has no domain at all, run `railway domain --port 80` (the `Dockerfile` serves on 80). Pre-launch the Railway address (`*.up.railway.app`) is the app's address: don't ask about custom domains. Cloudflare and `APP_HOST` are launch items (`prerequisites.md`).
   - **`SOLID_QUEUE_IN_PUMA=1`**, only if missing, as a fixed value.
   - **`SECRET_KEY_BASE`**, only if missing: production gets its own, generated straight into Railway, unseen: `railway variables --skip-deploys --set "SECRET_KEY_BASE=$(bin/rails secret)" >/dev/null 2>&1`. Never copy dev's.

4. **Variables, by name only.**
   - Railway's names: `railway variables --json | jq -r 'keys[]'`. Local names **with a value**: `grep -E '^(export )?[A-Z_][A-Z0-9_]*=.+' .env | sed -E 's/^export //; s/=.*//'`. Blank lines in `.env` are never copied.
   - Never copy: `APP_PORT`, `DATABASE_URL`, `SOLID_QUEUE_IN_PUMA`, `SECRET_KEY_BASE` (step 3 owns those), `OWNER_NAME`, `OWNER_EMAIL` (dev only).
   - Show the missing names, one line each, and ask once: "Copy these to Railway?" On yes, copy each one by reading only its line, never loading `.env` into the shell, all output discarded:
     `v=$(grep -m1 -E '^(export )?NAME=' .env | cut -d= -f2- | sed -E 's/^"(.*)"$/\1/; s/^'"'"'(.*)'"'"'$/\1/'); railway variables --skip-deploys --set "NAME=$v" >/dev/null 2>&1 && echo "NAME copied" || echo "NAME failed"`
   - Report "copied N variables" and the names. Never values.

5. **Deploy.** From step 3's JSON, see whether the service builds from a GitHub repo, and which branch.
   - **From the repo, watching `main`:** `git push origin main`. If that sent new commits, it starts the deploy. If it said "Everything up-to-date" but steps 3–4 changed anything, run `railway redeploy --yes` so the new variables take effect.
   - **No repo connected:** `railway up --detach`.
   - Never both: that deploys twice.

6. **Check it's live.** Wait until the **new** deployment is SUCCESS (poll `railway status --json` for the latest deployment's status, every ~15s, up to ~10 minutes; on the GitHub path, first wait for a deployment newer than before the push). Only then: `curl -sS -o /dev/null -w '%{http_code}' https://<domain>/up`. 200 means live. If it FAILED or never answers: `timeout 20 railway logs --deployment 2>&1 | tail -50` (logs stream forever without a limit), say in one sentence what broke, and offer to fix it (a production error gets a failing test first, per CLAUDE.md).

7. **Report** in two or three lines: the live link, and whether errors reach Honeybadger (its key is on Railway).

Rules:
- **Add, never overwrite.** Claude only creates what Railway is missing. A variable or domain Railway already has (`APP_HOST`, a custom domain, `DATABASE_URL`, any key) is the student's: never change or remove it, even if `.env` differs. If one looks wrong (empty, say), say so and ask; change it only on an explicit yes for that one name.
- **Never print, echo or repeat a value from `.env` or Railway.** Names and outcomes only. Never `. ./.env` or `source .env`. Never run `railway variables` except as `--json | jq -r 'keys[]'` or `--set … >/dev/null 2>&1`.
- Every command for the human is `! ./camp …` (e.g. `! ./camp connect railway` if Railway's login expired).
- One question at a time, last thing in the reply.
