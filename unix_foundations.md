# Thin'x: Thinking in Unix

> You don't have to learn to program. You do have to learn to think.
>
> Every command here answers one question you should be able to ask about any computer you're typing into. The questions apply to any computer. The commands are the Unix answers, from the family that macOS, Linux, servers and the camp all belong to. Windows asks the same questions in a different language (GSD Camp doesn't cover the Windows side for now). Claude will run these for you, but you need to know which question to ask, and what the answer means.

---

## 1. Where am I?

You have two computers: your Mac, and the camp (a Linux container running inside Docker on your Mac). Their terminals look identical. Always know which one you're typing into.

```bash
uname -s
```

Prints `Darwin` on your Mac, `Linux` in the camp. That's the fastest answer to "which computer is this?"

In the camp, your prompt also starts with a green `camp:`. On your Mac it doesn't.

```bash
pwd
```

**P**rint **w**orking **d**irectory: which folder you're in. In the camp it's usually `/app`, which is your project folder on your Mac, shared into the camp. Change a file in one place and it changes in the other.

Paths are written from `/`, the **root**: the top folder everything else sits inside. A few shortcuts:

| Shortcut | Means |
|---|---|
| `/` | the root, the very top |
| `~` | your home folder: `/Users/yourname` on your Mac, `/home/…` in the camp |
| `.` | the folder you're in now |
| `..` | one folder up |

```bash
ls          # what's in this folder?
ls -la      # everything, including hidden files (names starting with .), with details
cd app      # go into the folder "app"
cd ..       # go up one folder
cd          # go home
cd -        # go back to the folder you were just in
mkdir notes # make a folder called "notes"
cat file.txt   # print a file's contents
```

Press **Tab** while typing a file or folder name and the shell finishes it for you. It saves typing, catches typos, and handles names with spaces (otherwise wrap them in quotes: `cd "My Folder"`).

---

## 2. How do I get out?

Almost any program running in a terminal stops with **ctrl-c**. Sometimes you press it twice. Learn this first: no program can trap you once you know it.

A few programs want something different:

| You're in | Leave with |
|---|---|
| A running program (a server, a stuck command) | `ctrl-c` |
| A page-by-page viewer (`man`, `less`, `git log`) | `q` |
| A shell (including the camp's) | `exit`, or `ctrl-d` |
| vim (`git commit` can drop you in it) | `Esc`, then type `:q!` and Enter (quit without saving) |

---

## 3. What operating system is this?

`uname` (short for "Unix name") reports on the **kernel**, the core of the operating system that talks to the hardware and runs programs.

```bash
uname -a
```

Everything in one line: kernel name, machine name, kernel version and chip type.

| Option | Shows | In the camp | On your Mac |
|---|---|---|---|
| `uname -s` | Kernel name | `Linux` | `Darwin` |
| `uname -r` | Kernel version | `6.10.14-linuxkit` | `24.x.x` |
| `uname -m` | Chip type | `aarch64` or `x86_64` | `arm64` (Apple Silicon) or `x86_64` (Intel) |
| `uname -n` | Machine name | the container's ID | your Mac's name |

The kernel isn't the whole story. "Linux" doesn't tell you which *distribution* (Debian, Ubuntu…), and "Darwin" doesn't tell you which macOS version. For that:

```bash
cat /etc/os-release    # in the camp (Linux): e.g. Debian 12 "bookworm"
```

```bash
sw_vers                # on your Mac: e.g. macOS 15.x
```

`linuxkit` in the camp's kernel version is a clue: it's the small Linux that Docker Desktop runs on your Mac so containers have a Linux to run on.

---

## 4. Where does this program come from?

Programs aren't "part of Unix." Something installed each one. When a tool behaves strangely, the first question is *which copy am I running?*

```bash
which git
```

Shows the path of the program that runs when you type `git`, e.g. `/usr/bin/git`.

```bash
git --version
```

Almost every tool answers `--version`. Your Mac and the camp each have their **own** git, installed separately, and they can be different versions. That's normal: both work on the same files.

```bash
dpkg -S /usr/bin/git    # in the camp: which Debian package installed this file?
```

**Same name, different program.** `ls` on your Mac and `ls` in the camp come from different families (BSD vs GNU), and some single-letter options mean different things:

```bash
ls -FGaw
```

On a Mac: mark folders, color, show hidden files. On plain Linux it fails with `option requires an argument -- 'w'`, because there `-w` sets the line width and `-G` hides a column. The camp smooths this one over so your Mac habit still works, but the lesson stands: when a familiar command errors, ask *which version am I talking to?*

In the camp, programs come from the image recipe, `Dockerfile.dev` (the `apt-get install` line). On your Mac, git usually comes from Apple's Command Line Tools or Homebrew.

---

## 5. What survives a restart?

A container is disposable: rebuild it and its files are gone, **except** for folders kept in a *volume*. Knowing which is which explains a lot of "it was working yesterday" mysteries.

```bash
ls -la ~
```

Lists your home folder in the camp, hidden files included (the `-a`; files starting with `.` are hidden). What's kept, per `compose.yml`:

| Path | Kept? | Holds |
|---|---|---|
| `/app` | ✅ It's your Mac's project folder | your code, `.env` |
| `~/.claude` | ✅ volume | Claude Code login, settings, past sessions |
| `~/.railway` | ✅ volume | Railway CLI login |
| `~/.config/gh` | ✅ volume | GitHub CLI login |
| Everything else in `~` | ❌ | gone on rebuild |

```bash
./camp down                 # on your Mac: stops the camp. Volumes kept.
docker compose down -v      # on your Mac: stops it AND deletes the volumes. A factory reset (for everything inside the ./camp container).
```

`-v` means `--volumes`. Use it only when you mean "erase everything": the database, logins, Claude history. Your code in `/app` is never touched.

---

## 6. Is something still running?

Programs started in the background keep running after you close the window that started them, as long as the camp is up. The camp stays up until `./camp down`. "I closed it but it's still there" is normal Unix behavior, not a bug.

```bash
curl -s -o /dev/null -w "%{http_code}\n" localhost:3000/up
```

Asks the app "are you alive?" `200` means the server is running. `000` means nothing is answering on port 3000.

```bash
cat tmp/pids/server.pid
```

Rails writes its server's **process ID** (PID) here: the number the operating system uses to identify a running program.

```bash
kill "$(cat tmp/pids/server.pid)"
```

Politely asks that process to stop. "Port 3000 already in use" or "A server is already running" errors mean an old server is still alive. This is the fix. (On your Mac or in fuller Linux installs, `ps aux` lists everything running. The camp's slim image doesn't include it.)

---

## 7. What settings is a program seeing?

Programs read settings from **environment variables**: named values like `OWNER_EMAIL`. In the camp, many come from your `.env` file.

```bash
printenv | cut -d= -f1 | sort
```

Lists variable **names only**. Never run plain `env` or `printenv` in front of anyone, in a screen share, or in a chat with an AI: it prints every value, including your secret keys.

```bash
[ -n "$OWNER_EMAIL" ] && echo "set" || echo "missing"
```

Checks one variable without revealing it.

---

## 8. Can I reach that service without a key?

Reading public code needs no account. Writing (pushing) does.

```bash
git clone https://github.com/rails/rails.git
```

Anyone can clone and `git pull` a public repo over HTTPS, no key or login needed.

```bash
gh auth login
gh auth status
```

Logs the GitHub CLI into your account (browser login), then checks it. In the camp this also lets `git push` work, with no SSH key needed.

---

## 9. How do I find out more?

```bash
man uname
```

The **man**ual page for any command. Space to scroll, `q` to quit.

```bash
uname --help
```

Shorter help, on most Linux tools. (Mac versions of some tools don't support `--help`; use `man` there.)

---

## 10. How do I change files?

```bash
cp notes.txt notes-backup.txt   # copy
mv notes.txt ideas.txt          # move or rename
rm ideas.txt                    # delete
```

**`rm` has no trash.** Once a file is deleted it's gone. `rm -r folder` deletes a folder and everything in it. `rm -rf` does the same and never asks first. Read the command twice before you press Enter. (Code that git has saved can be brought back. Anything else can't.)

```bash
less log/development.log      # read a long file page by page (q to quit)
tail -f log/development.log   # watch the end of a file as it grows (ctrl-c to stop)
```

---

## 11. How do commands connect?

Small programs chain together. These symbols turn up in commands everywhere, including the ones above:

| Symbol | Means | Example |
|---|---|---|
| `\|` | send this command's output into the next one | `printenv \| cut -d= -f1 \| sort` |
| `>` | write the output to a file (replaces what's there) | `ls > files.txt` |
| `>>` | add the output to the end of a file | `date >> log.txt` |
| `&&` | run the next command only if this one worked | `cd app && ls` |
| `\|\|` | run the next command only if this one failed | `… && echo set \|\| echo missing` |
| `$( … )` | put a command's output inside another command | `kill "$(cat tmp/pids/server.pid)"` |

The pipe `|` is the core Unix idea: each tool does one thing well, and you connect them.

---

## The habit

Before you ask "why doesn't this work?", ask:

1. **Which computer** am I on? (`uname -s`, `pwd`)
2. **Can I get out?** (`ctrl-c`, `q`, `exit`)
3. **Which copy** of the program is running? (`which`, `--version`)
4. **Will it survive** a restart? (volume or not)
5. **Is something old** still running? (`curl …/up`, the PID file)
6. **What settings** does it see? (names, never values)

That's not programming. That's thin'x: thinking about the machine in front of you.
