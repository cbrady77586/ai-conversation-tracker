Build an n8n workflow as importable JSON. It runs every night at 11:59 PM and writes one
markdown note about my GitHub activity for that day. Use placeholders for anything personal.
I will fill them in inside n8n.

Nodes, in order:
1. Schedule Trigger: daily at 11:59 PM.
2. Code: set the config (a placeholder for my GitHub login and one for my notes folder). Work
   out the day's start and end in local time. If earlier nights were missed, start from the
   day after the newest existing note.
3. HTTP Request: POST to https://api.github.com/graphql with the query below. Authenticate
   with an n8n GitHub credential. Never put a token in the JSON.
4. Code: count repos with commits, commits I authored, and pull requests I opened. Set
   had_activity to true when any count is above zero.
5. Code: build the note. Frontmatter fields: date, had_activity, repo_count, commit_count,
   pr_count. Then list the commits and pull requests with links.
6. Write the note to <NOTES FOLDER>/github/YYYY-MM-DD.md.

Rules:
- No tokens, usernames or real paths in the JSON.
- If GitHub returns an error, write the note anyway and put the error in it, so a failed
  night is visible.
- Check the n8n docs for current node names and parameters before you write the JSON.

<PASTE THE QUERY HERE>
