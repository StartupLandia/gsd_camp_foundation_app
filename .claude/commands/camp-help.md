Get help from the GSD Camp community: answer from past questions, or post a new one. Plain language: the human may not be a developer (see `working-principles.md`).

Questions go to the template's public GitHub Discussions (Q&A): `StartupLandia/gsd_camp_foundation_app` (`CampStatus::TEMPLATE_REPO`), never the owner's own repo. They are public: answers help the next owner too.

Typing `/camp-help <anything>` is the human asking for help. If they typed nothing after it, ask "What's going wrong?" and stop.

1. **Try first.** If it's something Claude can answer or fix from this repo (CLAUDE.md, the skills, the code, `/camp-status`), do that and say so. Post only what Claude can't resolve.

2. **Search past answers.** Pick 2–4 key words from the problem (an error message, a command name) and search:
   `gh api graphql -f q='repo:StartupLandia/gsd_camp_foundation_app <words>' -f query='query($q:String!){search(query:$q,type:DISCUSSION,first:5){nodes{... on Discussion{title url answer{body}}}}}'`
   A match with an answer: give the answer in plain words plus the link, then ask "Did that fix it?" and stop. Only post when nothing matches or they say it didn't help.

3. **Draft the question.** A clear title (what's wrong, under ~70 characters) and a body:
   - **What I was doing:** the command or step.
   - **What happened:** the error, copied exactly (trimmed to the relevant lines).
   - **What I tried:** including anything Claude tried in step 1.
   - **Setup:** `bin/camp-status` lines that aren't ✅, and which template version they started from. "Use this template" copies the kit as one fresh commit with no shared history, so look it up by date: the template's newest commit at the moment the copy was made.
     `gh api "repos/StartupLandia/gsd_camp_foundation_app/commits?per_page=1&until=$(git log --max-parents=0 --format=%cI | tail -1)" --jq '.[0].sha[0:7]'`
     Write it as `Template: <sha> (copied <date>)`. If the command fails, leave the line out.
   - End with: `Posted via /camp-help.`

4. **Clean it. It's public.** Remove: any value from `.env` or Railway, names, emails, domains, customer data, and anything about what the owner's app does (feature names, models, business details). Template file names, commands and error text are fine. When in doubt, leave it out.

5. **Show the draft** in full and ask **"Post this publicly?"** One question, then stop. Edit and show again if they want changes.

6. **On yes, post** with their GitHub login (`gh auth status` must pass; if not, `! ./camp connect github` first):
   - IDs: `gh api graphql -f query='{repository(owner:"StartupLandia",name:"gsd_camp_foundation_app"){id discussionCategories(first:20){nodes{id name}}}}'` → the repository `id` and the `Q&A` category `id`.
   - Post: `gh api graphql -f repo=<id> -f cat=<id> -f title='<title>' -f body='<body>' -f query='mutation($repo:ID!,$cat:ID!,$title:String!,$body:String!){createDiscussion(input:{repositoryId:$repo,categoryId:$cat,title:$title,body:$body}){discussion{url}}}'`
   - Report the link in one line: answers show up there, and GitHub emails them when someone replies.

Rules:
- Never post without the yes in step 5. Never post to the owner's own repo.
- Never print, echo or repeat a value from `.env` (CLAUDE.md).
- One question at a time, last thing in the reply.
