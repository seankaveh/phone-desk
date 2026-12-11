---
name: desk
description: The user is back at their desk, so phone mode ends and the normal loop resumes (localhost, preview panes, terminals, diffs). Use when the user types /desk or says they're back at their desk or laptop after /phone.
---

# Back at the desk

Phone mode is off. The user has a full screen, a mouse and a keyboard again, so links to localhost, the preview
and diff panes, terminals and file paths are all fine.

1. **Hand over what was held.** Read `.claude/held.md` in the working folder (and anything you parked in this
   session that isn't written there). Give it to the user in one short list, most urgent first, one line each.
   If nothing was held, say so in one line.
2. **Set each item up, don't just list it.** Open the page that needs reviewing, start the dev server, put the
   command they need to run in a ready-to-run code block, point to the exact file and line. The goal is that
   each item takes them one action.
3. **Offer the desk-only checks phone mode skipped.** If you shipped something on screenshots alone, name the one
   or two things worth a live look now (an interaction, a full-page layout, the diff before a merge).
4. **Clear the list as items are done.** Remove each line from `.claude/held.md` once it's handled, and delete
   the file when it's empty.
5. **Tell any background agent or subagent you briefed with "the user is on their phone" that they're back at
   their desk.**
