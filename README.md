# Keeping Track of My AI Conversations

My agent starts every session with no memory of the last one. So I stopped trying to remember for it. Files remember instead, and the agent writes them. I use this for code and for other work, such as writing and planning. This guide shows the setup so you can build your own with Claude Code or Codex. My notes live in Obsidian, but any folder of markdown files works.

The system works across all your projects at once. One board shows every project and its next step. One log holds every session, with the command to reopen it. One nightly note says what you pushed to GitHub.

> [!NOTE]
> **How far to trust this**
>
> Claude Code wrote this guide by reading my working setup. It then took my personal details out of the scripts. I run the originals every day on Claude Code 2.1.339 on Debian Linux, with version 3.24.0 of Every's compound-engineering plugin. Claude tested the cleaned-up scripts on Linux. I have not run those copies myself, and nobody has tested them on macOS or Windows. Paths, shell tools and hook behavior may differ on your setup. Treat the scripts as a starting point and have your agent adapt them.
>
> I have not run the starter `/wrap` or the n8n build prompt yet.
>
> I have not run the Codex version. The Codex notes come from OpenAI's docs as of December 2026. Ask Codex to check them against its current docs before you build.

## What you end up with

- You can find any past conversation by searching one file, then reopen it with one command.
- Every project has a one-line "next step" that a fresh session picks up without you explaining anything.
- One table shows every project, its next step, and how long since anyone touched it. Since it is a table (Obsidian base), you can save filtered views.
- A nightly note says whether you pushed work that day. It reads GitHub, so it does not depend on your memory. This part is optional.

## A day with it

1. In the morning I open the board. Each project shows its next step and when I last touched it. Last night's GitHub note says whether I pushed anything.
2. I start a session in one project. Two hooks add the session to a log, with the command to reopen it.
3. The agent reads the project's working doc and starts from its last line. I explain nothing.
4. I work. Some days that is code. Other days it is a newsletter draft or a plan.
5. I type `/wrap`. The agent updates the working doc and the project's board note.
6. Two days later I want that conversation back. I search the log for a word I typed and run the resume line. (Doing this is rare.)

```mermaid
flowchart TD
    A[Start a session] --> B[Hooks add an entry to the session log]
    B --> C[Agent reads the working doc and its last line]
    C --> D[Work]
    D --> E[Type /wrap]
    E --> F[Agent updates the working doc]
    E --> G[Agent updates the project's board note]
    G --> H[Board shows every project]
    D -. push .-> I[GitHub]
    I --> J[Nightly check writes one note]
    H --> K[Next morning: read the board and last night's note]
    J --> K
```

## Start here

Paste this into Claude Code or Codex. Fill in the two paths. It builds the first two parts and stops so you can look.

````
I want a system that keeps track of my AI sessions, stored as markdown in <NOTES FOLDER>.
My code lives in <CODE FOLDER>. Build steps 1 and 2, then stop and show me what you made.

Step 1. Add these rules to my global instruction file. If you are Claude Code, that is
~/.claude/CLAUDE.md. If you are Codex, that is ~/.codex/AGENTS.md. Keep anything already there.
- Every project has a working doc called WORKING.md in its root. Read it before doing anything.
- Before you stop, update it: what you decided, what changed, and the next action.
- The last line of the working doc is the next action, small enough to start without thinking.

Step 2. Create a folder called Board in my notes folder. Add one note per project in my code
folder. Each note has these frontmatter fields: type: project, status: active, next, touched
(a date), repo. Then create a file called Projects.base in the same folder that shows every
note where type is project, in a table with the columns file name, status, next and touched,
sorted by touched, newest first.

Do not build these yet. I will ask for each one later:
- A /wrap command that updates the working doc and the project's Board note.
- Two hooks that log every session with the command to reopen it.
- A nightly check of my GitHub activity that writes one note per day.
````

## The parts

1. **Working doc.** One file per project. It holds decisions and the next action.
2. **Board.** One small note per project, plus a table that shows them all.
3. **/wrap.** A command you type at the end of a session. The agent updates the working doc and the board note.
4. **Session log.** Two hooks add an entry to a log file each time you start a session. A hook is a script the agent runs on its own when something happens, like a session starting.
5. **Nightly GitHub check.** A scheduled job writes one note per day saying whether you pushed any work.

Three extras: `/day` plans the morning from the board, `/handoff` writes a file for picking up in a new session, and `/recover` finds sessions lost to a crash.

Build them in that order. Use each one for a few days before adding the next.

## How each part works

### Working doc

A markdown file in each project, read at the start of every session and updated at the end. It holds decisions, a short log of each session, and next actions.

**Where it lives.** In a code project, the working doc lives in the repo, next to the code. For other work, such as a newsletter or a plan, it lives in my notes folder beside that project's files. A small project may have no working doc. Its board note is enough.

I do not copy the working doc into the board. The board note holds just enough: the next step, the date, and one log line per session. The detail stays in one place. I can still see my code projects and my other projects side by side.

The rule that matters most: the last line is the next action, written small enough to start without thinking. "Fix the date bug in `parse.ts`" works. "Keep improving parsing" does not.

### Board

One note per project in a `Board` folder.

**Where it lives.** The `Board` folder sits in my notes vault, next to the `.base` file that draws the table. A code project gets a note here too. Its `repo` field names the repo. The code stays where it is.

The frontmatter holds the facts:

```yaml
type: project
status: active
next: Fix the date bug in parse.ts
touched: 2026-12-08
deadline:
repo: my-app
```

An Obsidian Base turns those notes into a table. A Base is a `.base` file that builds views from note frontmatter ([Obsidian help: Bases](https://help.obsidian.md/bases)). I use these views:

- **Active**: every project with `status: active`, with its next step.
- **Deadlines**: active projects that have a deadline, soonest first.
- **Quiet**: anything untouched for 14 days or more.
- **Code** and **Notes**: the active list, split by where the project lives.
- **Waiting on me**: every note that carries the `#waiting-on-me` tag, shown as cards. The `/wrap` section explains the tag.

Example rows, mixing code and other work:

| Project    | Next                                        | Touched    |
| ---------- | ------------------------------------------- | ---------- |
| my-app     | Fix the date bug in parse.ts                | 2026-12-08 |
| newsletter | Draft Thursday's issue from the saved links | 2026-12-07 |
| workshop   | Cut the demo to ten minutes                 | 2026-12-05 |
| plant-bot  | Stop it texting me at 3 AM                  | 2026-12-02 |

Why one note per project instead of one big board file: when two sessions update one file at the same time, one overwrites the other. Separate notes don't collide.

### /wrap

A command you type before closing a session. Mine does this:

1. Updates the working doc.
2. Rewrites the board note's `next` and `touched` fields.
3. Adds one dated line to a `## Log` section in the board note.
4. In a code project, it also reviews the code and opens a pull request. The next section shows how.

If the session leaves a question only I can answer, `/wrap` adds a `## Waiting on you` section with a `#waiting-on-me` tag. The Waiting on me view lists every note with that tag. I write my answer under the question, often from my phone. The next session reads the answer, acts on it and deletes the question.

### Where Every's compound-engineering plugin fits

My `/wrap` and `/handoff` call [Every's compound-engineering plugin](https://github.com/EveryInc/compound-engineering-plugin) when the session is in a code project. In my Obsidian notes vault they skip it. The command text tells the agent how to choose: a git repo means a code project.

**`/wrap` in a git repo** runs four plugin skills in order. It fixes what each one finds before starting the next.

1. `/ce-simplify-code`
2. `/ce-code-review quick`
3. `/ce-commit-push-pr`
4. `/ce-compound`, for anything worth keeping in `docs/solutions/`

**`/wrap` in the notes vault** skips all four. It updates the working doc and saves what I learned into my context files.

**Both paths** end the same way. The agent updates the project's board note.

**`/handoff`** makes the same split. In a code project it writes `docs/handoffs/<topic>.md` and prints `/ce-handoff resume <path>` for the next session. In the vault it writes a handoff note beside the working doc.

My global instruction file sets the rest. In code projects the agent plans with `/ce-plan` and builds with `/ce-work`. It leaves the plugin out of the vault unless I ask.

The plugin owns the code quality loop inside one repo. My layer adds the parts that sit across projects: the board, the session log and the nightly check. A starter `/wrap` is in Appendix B.

### Session log

Every session adds an entry to one file, newest first:

```
## 2026-12-08

- **11:50** · startup · `~/code/my-app` · my-laptop
  "Fix the login bug where the redirect loops after..."
  `claude --resume 3f2a9c1e-7b4d-4e8a-9c2f-1d5b6a7e8f90`
```

To get a conversation back, search the file for a word from your first message. Then open a terminal in that folder and run the last line.

It takes two hooks because neither one can do the job alone. The session start hook runs before you type, so it cannot see your first message. The prompt hook sees your message but does not know the session just started. So the first hook saves the start details to a scratch file, and the second writes the entry on your first prompt and deletes the scratch file. A session you open and never type in leaves nothing behind.

The scripts are in Appendix A.

**Why not just use `/resume`?** I started the log because I kept needing a session ID I did not have. Claude Code does have a picker. `claude --resume` with no ID lists your sessions, and `Ctrl+A` widens the list to every project on the machine ([sessions docs](https://code.claude.com/docs/en/sessions)). Use it. I keep the log for what the picker does not give me:

- One plain file I can search from my phone or any editor, by the words I typed.
- A record that stays after the transcript is gone. The entry cannot reopen a deleted transcript. It still tells me when and where I did the work.
- A file an agent can read, so a new session can find an old one for me.
- The same format for Codex, or any agent that has a session ID.

### Nightly GitHub check

I use an n8n workflow that runs at 11:59 PM. n8n is a workflow automation tool you can self-host. You connect steps called nodes on a canvas, a bit like Zapier with code steps when you need them.

The workflow makes one call to the [GitHub GraphQL API](https://docs.github.com/en/graphql) at `https://api.github.com/graphql`. The query asks for two things:

- My 25 most recently pushed repos, and the commits on each repo's default branch for that day.
- A search for pull requests I opened that day.

It authenticates with a [fine-grained personal access token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens) that can only read. Give it read access to Contents, Metadata and Pull requests. Without Contents, GitHub lists the repos but refuses to return any commits. You can try queries in GitHub's [GraphQL Explorer](https://docs.github.com/en/graphql/overview/explorer) before building anything.

The full query and a prompt that builds the workflow are in Appendix C. I am not sharing my workflow file, because it holds my settings.

Then it writes a note:

```yaml
date: 2026-12-07
had_activity: true
repo_count: 2
commit_count: 9
pr_count: 1
```

It reads GitHub, so it counts work from every machine and every cloud session. A [scheduled GitHub Action](https://docs.github.com/en/actions/writing-workflows/choosing-when-your-workflow-runs/events-that-trigger-workflows) or a cron job can run the same query without n8n.

Things I learned:

- The count runs lower than the green squares on your GitHub profile. The query counts commits and opened pull requests only. Issues and code reviews are left out. A fine-grained token also can't see private repos owned by an organization.
- The profile contribution graph needs a classic token with broader access. I chose not to give a nightly job that much access.
- Let the note carry alerts. Mine warns me when the token is about to expire.
- If a night gets missed, the next run fills the gap. It finds its last run by reading the newest note's filename, so never move or archive the newest note.

### The extras

- **/day**: reads last night's GitHub note, the board and my calendar, asks what's on my mind, and writes a plan with time blocks.
- **/handoff**: writes one file per topic with what the next session needs to act. It rewrites that file in place, so links to it keep working.
- **/recover**: searches the agent's saved transcripts for sessions in a date range. It checks which files they made and writes a resume prompt for each one. Run the search in a subagent, so the transcripts don't fill your main session.

## Claude Code or Codex

The system is the same. The file locations change.

**Claude Code** ([hooks docs](https://code.claude.com/docs/en/hooks))

- Global instructions: `~/.claude/CLAUDE.md`. Project instructions: `CLAUDE.md` in the project.
- Commands: one markdown file each in `~/.claude/commands/`, typed as `/wrap`. Skills in `~/.claude/skills/` also work.
- Hooks: the `hooks` section of `~/.claude/settings.json`.
- Reopen a session: `claude --resume <session id>`, run in the folder the session started in.
- Transcripts: `~/.claude/projects/`. Mine keep about 30 days.

**Codex** ([hooks docs](https://learn.chatgpt.com/docs/hooks), [customization docs](https://learn.chatgpt.com/docs/customization/overview))

- Global instructions: `~/.codex/AGENTS.md`. Project instructions: `AGENTS.md` in the repo.
- Commands: skills, in `.agents/skills/` for one repo or your user folder for all repos.
- Hooks: Codex has `SessionStart` and `UserPromptSubmit`. Its docs mention `hooks.json` and `config.toml` for registering them. Check which one your version uses and which fields the hooks receive.
- Reopen a session: `codex resume <id>`. Check with `codex resume --help`.
- Transcripts: check where Codex keeps them.

## New to Obsidian

1. Install [Obsidian](https://obsidian.md) and pick one folder as your vault. A vault is a folder of plain markdown files, so your agent can read and write them directly.
2. Bases is a core plugin. Check that it is turned on in Settings, under Core plugins.
3. Link notes with `[[Note Name]]`. Rename notes inside Obsidian, because it updates the links. Renaming in the terminal does not.
4. Keep filenames plain. Avoid `[ ] # ^ | : * ? " < > /`, apostrophes and commas. Some break links. Some stop sync on phones.
5. Pick how the vault syncs before agents start writing to it: Obsidian Sync, git, or a cloud folder.

## Ideas to make it yours

- **Find any old conversation in ten seconds.** Search the session log for a word you remember typing. Copy the resume line.
- **Run five sessions at once without losing track.** Each session updates only its own project's board note, so they never collide. The board shows what each one moved.
- **Let agents ask you questions while you're away.** The "Waiting on you" view turns open questions into a list you can answer from your phone. The next session picks up your answers.
- **Catch a stalled project early.** The Quiet view lists anything untouched for two weeks. Each week, decide whether each one gets a next step or gets paused.
- **Count what you are trying to grow.** Point the nightly check at merged pull requests, deploys or published posts. Then the morning check-in tracks the thing you care about.
- **Turn sessions into posts.** Add one step to `/wrap`: "Suggest one short post about what changed." You built it anyway, so you might as well show it.

## Resources

**Obsidian**

- [Obsidian](https://obsidian.md): a free note app that stores notes as plain markdown files in a folder on your computer.
- [Obsidian help](https://help.obsidian.md): the official docs.
- [Properties](https://help.obsidian.md/properties): the fields at the top of a note, like `status` and `next`. Other tools call this frontmatter.
- [Bases](https://help.obsidian.md/bases): turns notes with properties into tables you can filter and sort. The board is a Base.
- [Obsidian Sync](https://help.obsidian.md/sync): Obsidian's paid sync service. Git or a cloud folder also works.

**Claude Code and Codex**

- [Claude Code docs](https://code.claude.com/docs/en/overview): Anthropic's coding agent that runs in your terminal.
- [Claude Code hooks](https://code.claude.com/docs/en/hooks): scripts that run when a session starts, when you send a prompt, and at other moments.
- [Claude Code skills and commands](https://code.claude.com/docs/en/skills): how to make commands like `/wrap`.
- [Claude Code sessions](https://code.claude.com/docs/en/sessions): `--resume`, the session picker, and where transcripts are stored.
- [Claude Code memory](https://code.claude.com/docs/en/memory): how `CLAUDE.md` instruction files load.
- [Codex docs](https://learn.chatgpt.com/docs): OpenAI's coding agent. Its [hooks](https://learn.chatgpt.com/docs/hooks) and [customization](https://learn.chatgpt.com/docs/customization/overview) pages cover the same ground.
- [compound-engineering plugin](https://github.com/EveryInc/compound-engineering-plugin): Every's plugin for planning, reviewing and shipping code with agents. My `/wrap` calls it in code projects.

**n8n and GitHub**

- [n8n](https://n8n.io) and the [n8n docs](https://docs.n8n.io): a workflow automation tool. It has a cloud version and a free self-hosted version.
- [Schedule Trigger node](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.scheduletrigger/): starts the workflow every night.
- [HTTP Request node](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.httprequest/): makes the call to GitHub.
- [GitHub GraphQL API](https://docs.github.com/en/graphql) and its [Explorer](https://docs.github.com/en/graphql/overview/explorer): the API the nightly check uses, and a page to try queries in.
- [Personal access tokens](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens): how to make the read-only token.

**For the scripts**

- [jq](https://jqlang.org): a command-line tool for reading JSON. The hooks use it to read what the agent sends them.

## Appendix A: the session log scripts

You need `jq` installed. The scripts are POSIX shell. I run them on Linux. They should run on macOS, but I have not tested that.

### 1. Create the log file

Create the log file wherever you keep notes. It must contain the marker line. New entries go directly below it.

```markdown
# Session Log

<!-- session-log: newest entry first. Do not remove this line. -->
```

### 2. Save the two scripts

Save these in `~/.claude/hooks/` and make them executable with `chmod +x`. Change the two lines marked at the top of the second script.

[`hooks/session-log.sh`](hooks/session-log.sh)

[`hooks/session-log-prompt.sh`](hooks/session-log-prompt.sh)

### 3. Register the hooks

For Claude Code, add this to `~/.claude/settings.json`. Replace `/home/YOU` with your home folder. On Linux that is `/home/<username>`. On a Mac it is `/Users/<username>`. If the file already has a `hooks` section, merge these two entries into it.

[`hooks/settings-snippet.json`](hooks/settings-snippet.json)

For Codex, register the same two scripts as `SessionStart` and `UserPromptSubmit` hooks. Ask Codex to check that its hooks send `session_id`, `cwd`, `source` and `prompt` under those names. If they differ, change the `jq` lines. Then change `RESUME_CMD` to `codex resume`.

### 4. Test it

Start a new session and type anything. The entry should appear in your log file. If it doesn't, read `~/.claude/state/session-log/errors.log`.

## Appendix B: a starter /wrap

Save this as `~/.claude/commands/wrap.md`. Change the notes folder. For Codex, save it as a skill.

[`commands/wrap.md`](commands/wrap.md)

## Appendix C: the nightly GitHub check

### The query

This is the query my workflow sends, with nothing of mine in it. Try it in the [GraphQL Explorer](https://docs.github.com/en/graphql/overview/explorer) first.

[`github-check/query.graphql`](github-check/query.graphql)

The variables:

- `fromGit` and `toGit`: the start and end of the day, as ISO 8601 timestamps. Build them in your local time zone. A window built in UTC can put a late-night run on the wrong day.
- `prQuery`: a GitHub search string, like `author:YOUR_LOGIN is:pr created:2026-12-07..2026-12-08`.
- `commitLimit`: how many commits to return per repo. I use 50 per day covered, up to 100.

The query returns each commit's author, so you can count only your own commits.

### A prompt that builds the workflow

Paste this into Claude Code or Codex, with the query from `github-check/query.graphql`. My workflow writes the note with n8n's Read/Write Files from Disk node. That needs n8n running on a machine that can reach your notes folder.

[`github-check/build-prompt.md`](github-check/build-prompt.md)
