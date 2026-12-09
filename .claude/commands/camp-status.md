Run `bin/camp-status` and show the human its output exactly as printed. It reports whether this camp is ready to **build** and ready to **deploy**.

Then, for each item that isn't ✅, in order (build first, then deploy):

1. Say in one plain sentence what's missing and why it matters. No jargon: the human may not be a developer (see `working-principles.md`).
2. Do the parts that are Claude's job, after a one-line heads-up:
   - **Tools ready**: run `bundle install` or `bin/rails db:migrate` as the hint says.
   - **Your name and email set**: don't send the human to edit `.env`. Ask "Want me to set these up now?" If yes:
     1. If `gh auth status` fails, have them run `! ./camp connect github`. (If they'd rather not, just ask for their name and email.)
     2. Read them from GitHub: `gh api user --jq '.name'` and `gh api user/emails --jq '.[] | select(.primary) | .email'`.
     3. Show both, ask them to confirm or correct, then write `OWNER_NAME` and `OWNER_EMAIL` into `.env` (change or add those two lines only).
     4. Tell them: this is the email they sign in with, so on a Mailgun sandbox it must be an authorized recipient.
   - **SECRET_KEY_BASE**: `./camp` generates it into `.env` itself (`bin/camp-fill-secret`). If it's missing, run `bin/camp-fill-secret`; it prints nothing. Never generate it any other way and never show it.
   - **GitHub authenticated, can push**: if not logged in, have them run `! ./camp connect github`. If this copy points at the template or someone else's repo, ask "Want me to create your own GitHub repo for this app?" If yes:
     1. Where: run `gh api user/orgs --jq '.[].login'`. If it lists any organizations, ask once: under their own name or one of those. None: their own name, no question.
     2. Ask once: private or public?
     3. `git remote rename origin upstream`, then `gh repo create [<org>/]<app-name> --private` (or `--public`) `--source . --remote origin --push`.
   - **GitHub repo is private**: new copies start public so a Mac with no GitHub login can download them (README, step 2). This is the developer-in-the-loop moment, so say it plainly, in your own words:
     1. Right now anyone on the internet can read this code. Soon real people will use it, and the internet is not a gentle place: bots probe every new site within hours, and a leaked key or an open database costs real money.
     2. Ask: has a developer looked at this yet? A few hours at the start (deploy, backups, secrets) is the professional move. Offer the [vibe coding risk check](https://calendly.com/startuplandia/vibe-coding-risk-check).
     3. Then ask "Want me to make the repo private now?" If yes: `gh repo edit --visibility private --accept-visibility-change-consequences`, then re-run `bin/camp-status`.
   - **Railway authenticated**: if not logged in, have them run `! ./camp connect railway`. Linking the project and copying variables happen in `/camp-deploy`, not here: never offer to send anything to Railway from this check.
3. Tell the human what they must do themselves: anything that needs their account or a browser login (`./camp connect railway`, `./camp connect github`, Mailgun dashboard keys). Give logins as `! ./camp connect …` so they run right here in Claude. Point at `api_accounts.md` for Mailgun, Railway and Honeybadger gotchas.

Rules:
- **Never print, echo or repeat a value from `.env`.** Report names and outcomes only.
- Any change to `.env` (including `OWNER_NAME` / `OWNER_EMAIL`) reaches the camp only after a restart. Right after writing it, give the restart line from CLAUDE.md: `/exit`, `exit`, then `./camp claude --continue` (the conversation picks up where it left off).
- Every command you give the human is a `./camp …` command: it works from their computer or inside the camp. Never tell them to run something "on your Mac" or "in the container".
- **One action question per reply, and it's the last thing you write.** Work through ❌ items one at a time: ask about the first, then stop and wait. Nothing after the question, no "optional", no "also".
- ⚪ items are recommended, not required. Mention them only once every ❌ is fixed, as their own question.
- When everything is ✅, say so in one line and stop.
