# Prerequisites

> What has to exist before each stage. `/camp-status` checks your accounts and keys; `/camp-deploy` checks and sets up the Railway project, database and domain.
> Account gotchas live in `api_accounts.md`.

## To build

- [ ] Docker installed, `./camp` runs
- [ ] Claude Code logged in
- [ ] GitHub account, logged in (`./camp connect github`), your own repo for this app
- [ ] Mailgun account (sandbox is fine), your email an authorized recipient, keys in `.env`
- [ ] Your name and email set (`/camp-status` does it)

## To deploy (pre-launch)

The Railway web address (`<app>.up.railway.app`) is the app's address for now. No custom domain needed.

- [ ] Railway account, logged in (`./camp connect railway`)
- [ ] A Railway project with Postgres and this repo as a service (Claude links and wires it in `/camp-deploy`)
- [ ] Railway domain generated, port 80 (Claude does it)
- [ ] Honeybadger account and key (recommended)

## To launch

Real users, real address. Not needed until launch day.

- [ ] Domain on Cloudflare, DNS pointed at Railway (custom domain added on the Railway service)
- [ ] `APP_HOST` set on Railway to the custom domain
- [ ] Mailgun on your own sending domain (off the sandbox), so anyone can receive sign-in emails
