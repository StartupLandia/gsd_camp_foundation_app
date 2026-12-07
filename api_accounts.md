# API Accounts

> Every outside account a student must create, what it costs, what trips them up.
> Logged for future review of the student setup experience. Dated findings; strike through, don't delete.

---

### Mailgun

Required to send transactional system email including passwordless magic links.

**Env keys:** `MAILGUN_API_KEY`, `MAILGUN_DOMAIN`, `MAIL_FROM`

**No tool in the container.** The `mailgun-ruby` gem calls Mailgun's HTTP API. Keys in `.env` are all it needs.

**Free plan (checked 2026-12-04):** $0 forever, 100 emails/day, 1 custom domain.

| | No card on file | Card on file (still $0) |
|---|---|---|
| Sending domain | Sandbox only (`sandboxXXXX.mailgun.org`) | 1 custom domain after DNS verification |
| Recipients | Max 5 **authorized recipients**, each must click a confirmation email | Anyone |

**Gotchas:**
- Sandbox: mail to an unauthorized address fails. Every address that receives a magic link must be added and confirmed first (max 5).
- Removing the limit takes a card on file plus a verified custom domain (DNS records), not just the card.
- **Sandbox mail lands in spam (seen 2026-12-04).** Mailgun's own test email to a Google Workspace inbox: delivered, but `2.0.0 OK DMARC:Quarantine ... gsmtp`. `mailgun.org` publishes `p=quarantine`, and the sandbox subdomain doesn't pass DMARC alignment, so Gmail quarantines it. Mailgun reports "Delivered". Tell students: **check spam, mark "Not spam."** Magic links will do the same. Only a verified custom domain (SPF/DKIM) fixes it.
- Choose the **US region** at signup. EU accounts use a different API host that our config doesn't set.

**Class path:** sandbox domain, student adds their own email as an authorized recipient. Enough to prove local and prod magic links. Card + custom domain is a later lesson ("real users").

**Compared: SendGrid.** Free plan retired 2025-05-28; new accounts get a 60-day trial (100/day), then $19.95/mo minimum. No sandbox recipient list; you verify the *sender* (single sender or domain) and can then mail anyone. Not viable for a free class path.

---

### Railway

Free trial, then usage-based. Sign up at railway.com, log in from the camp with `./camp connect railway`.

- The student only signs up and logs in. `/camp-deploy` creates the project, Postgres and app service, and deploys with `railway up` (no GitHub connection on Railway needed).
- Right after a first deploy says SUCCESS, the site can answer 502 for a minute while the database is set up. Normal.
- Variables reference other services by name: `${{Postgres.DATABASE_URL}}` breaks silently if the database service is renamed.
- Changing variables doesn't restart the app; a deploy or `railway redeploy` does.
- The `*.up.railway.app` address is fine until launch. Custom domain (Cloudflare) is in `prerequisites.md`.

### Honeybadger

Free plan is enough. Sign up at honeybadger.io, create a project (Ruby on Rails), copy **Settings → API Key** into `.env` as `HONEYBADGER_API_KEY`.

- Claude checks it with `bundle exec honeybadger test`: a fake error that should appear in your dashboard. Never paste the key into chat.
- The same key must be on Railway for production errors. `/camp-deploy` copies it (by name; the value is never shown).
- One project covers server and browser errors.

### Twitter / X API

_TBD (next week)_
