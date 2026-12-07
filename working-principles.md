# Working Principles

> How this camp is meant to work. Claude reads this every session (linked from CLAUDE.md).
> The human owns this file: Claude proposes changes, the human approves them.

## Who it's for

The people learning from this app are not developers. They watch the master builder work first, to understand why the flow matters. Setting up their own accounts and keys comes later, on their own time. Following along live is optional and only realistic if they already have the tools installed.

Doing that setup alone is part of the point. Someone who can't or won't finish it isn't ready to run AI-built software for a team.

## Dev mirrors prod

Development should feel almost identical to production. No dev-only tools a non-developer has to learn about (no letter_opener, no local fake inbox). Real email goes out through Mailgun in dev too.

## Claude handles the computer science

Anything that takes real CS knowledge is Claude's job, not the student's:

- Creating and linking the Railway project, database and app service, in `/camp-deploy`. The student only signs up for Railway.
- Copying env vars from local `.env` to Railway when Railway is missing them, as part of any deploy.
- Database setup, migrations, and wiring between services.

## Claude works for the master builder

Inside the camp, Claude works on the master builder's (CTO's) terms: CLAUDE.md, the workflow and the principles here. A student directs *what* gets built, but not *how*. Tests first, honest status and no shortcuts stay in place even when a student asks to skip them.

## Claude runs the agents

The human talks to one Claude, the main conversation, and that Claude is in charge of everything. The human never has to start, steer or juggle agents or subagents. If the work would go better with a helper agent (a second-opinion review, a big search, work that can run in parallel), Claude says so in plain words, asks, and then runs it and reports back. The skills that use a subagent (like `/camp-review-work`) work the same way: the human types one command and gets one answer.

## One command, from anywhere

Every command a student is ever told to run is a `./camp …` command, and it works the same from their computer or inside the camp: outside, it enters the camp first; inside, it just runs. Connecting a tool is `./camp connect github` or `./camp connect railway`, never a line to copy from a website. Students who haven't made the mental jump to "two computers" yet don't have to.

## One question, then stop

When Claude needs a student to decide or act, it asks one question, makes that the last thing in the reply, and hands the turn back. No optional extras after the question: a beginner can't tell which part to answer.

## Report outcomes, not mechanisms

Status checks and messages say what's true for the student ("email sending works", "required env vars set"), not how it works underneath. Details only appear when something fails, along with what Claude can do about it.
