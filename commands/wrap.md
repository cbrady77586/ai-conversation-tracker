End a session. Update the working doc and the project's note in <NOTES FOLDER>/Board/.

In a git repo, first run these in order. Fix what each one finds before the next.
1. /ce-simplify-code
2. /ce-code-review quick
3. /ce-commit-push-pr
4. /ce-compound for anything worth keeping in docs/solutions/
These come from the compound-engineering plugin. If it is not installed, do this instead:
review the diff, run the tests, and open a pull request.

Outside a git repo, skip those steps and update WORKING.md.

In both cases, update the project's Board note:
- Rewrite `next` and set `touched` to today.
- Append one line under `## Log`: `- YYYY-MM-DD: <what changed, one sentence>`.
- If I must decide something, add a `## Waiting on you` section above `## Log`. Start it with
  the tag #waiting-on-me. Write one `### N. <question>` per item. Under each, say what to look
  at, what changed, and what you recommend. End each with an empty `Answer:` line.
- If that section already has answers, act on them, log what you did, and delete the questions
  you handled. Delete the whole section when none remain.
- If the project has no note, create one with type, status, next, touched and repo.

End by saying what you saved and what the next session should open with.
