Show the human a one-screen guide to working in the camp. Plain language: they may not be a developer. No preamble, no follow-up question.

First check `.claude/commands/` and `./camp`'s usage comment (top of the `camp` file) for anything added since this guide was written, and include it. Then print the guide below, filled in. Keep the command lists as aligned code blocks, not tables (tables render too tall in the terminal):

---

**⛺ GSD Camp guide**

**Commands you give Claude**
```
/camp-status          check your setup first: everything green before you build
/camp-start-work      start something new: agree what to build, write it into scope.md
/camp-continue-work   back after a break: where we are, what's next
/camp-review-work     a careful senior-developer review of the work so far
/camp-finish-work     update the logs, run the tests, commit (after your yes)
/camp-deploy          put the app live on Railway and check it works
/camp-shot            show Claude your newest screenshot (/camp-shot 2, /camp-shot why?)
/camp-help "..."      stuck? ask the GSD Camp community (public Q&A, after your yes)
/camp-skills          this guide
```

**Commands you type in terminal**
```
./camp enter                      enter the camp (plain ./camp works too)
./camp leave                      leave the camp, back to your computer (or type exit)
./camp claude                     enter the camp and open Claude
./camp status                     is everything set up to build and deploy?
./camp connect github / railway   log in to GitHub or Railway
./camp server                     run your app at http://localhost:3000
./camp test                       run the tests
./camp shots                      choose the folder your screenshots are copied from
./camp reset                      wipe and rebuild the database (your code is safe)
./camp down                       stop everything for the day
```

**Files that matter**
- `scope.md`: what you want built. Written down *before* it's built.
- `product-output-logs.md`: what was actually built.
- `work-journal.md`: hours spent and how you worked.
- `.env`: your keys and settings. Never committed. **You** type secrets in; Claude never shows them.
- `api_accounts.md`: Mailgun and other account gotchas.

**When stuck**
- Something not set up? `/camp-status`.
- Can't select text? Hold **Option** while dragging.
- Not sure? Just ask Claude in plain words.
- Claude can't fix it? `/camp-help "what's wrong"`.

---
