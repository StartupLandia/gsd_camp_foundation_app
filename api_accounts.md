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

_TBD_

### Honeybadger

_TBD_

### Twitter / X API

_TBD (next week)_
