Look at the human's newest screenshot(s). Plain language: the human may not be a developer (see `working-principles.md`).

Arguments: `/camp-shot` (newest one), `/camp-shot 3` (newest three), `/camp-shot why is this button gray?` (newest one, then answer the question), or both (`/camp-shot 2 which looks better?`).

1. **Find the screenshots.** While the camp runs, `./camp` (on the human's computer, macOS or Linux) copies the 10 newest from the folder they chose (`CAMP_SHOTS_DIR`, `bin/camp-shots`) into `shots/copied/` every few seconds. The human may also save screenshots straight into `shots/`. Look in both. List the newest N, newest first, with their age:
   `find /app/shots /app/shots/copied -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' -o -iname '*.heic' \) -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n N`
   Open only the newest N.

2. **Nothing there?** Say so in one line and how to fix it:
   - `CAMP_SHOTS_DIR` blank or `none` in `.env`: "Type `exit`, run `./camp shots`, pick your screenshot folder, then `./camp claude` again." Or save the screenshot into `shots/` in the project.
   - Folder chosen but nothing copied: the copier runs only while `./camp` started the camp. Suggest `exit`, then `./camp claude`. Then take a screenshot (Mac: Cmd+Shift+4) and wait a few seconds.

3. **Read the image(s)** with the Read tool. If the newest is more than 10 minutes old, say how old before answering ("Your newest screenshot is from 2 hours ago; if you just took one, it may be saving to a different folder: `./camp shots`"), then carry on with it.

4. **Answer.** If there's a question, answer it about what's in the screenshot. If not, say in a line or two what you see that matters (an error, the page, what looks off) and ask what they'd like to do. Don't repeat personal details visible in the screenshot (emails, names, keys) back to the human; if a secret is visible, tell them to retake it without the key showing.

Never move, rename or delete anything in `shots/`: `shots/copied/` is managed by `./camp`, and the rest is the human's.
