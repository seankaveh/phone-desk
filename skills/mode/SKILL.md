---
name: mode
description: Toggle how the agent works with the user between phone mode and desk mode. Phone mode is for when they're away from their desk (Claude mobile app, Remote Control, any small screen), so every result reaches them as images, short videos and a few lines of text, never localhost, a preview pane, a terminal, a diff or a file path. Desk mode ends it and hands back everything that waited for their keyboard. Use when the user types /mode phone, /mode desk or /mode, or says "I'm on my phone", "I'm out", "on the go", "send me screenshots", "back at my desk" or "I'm back".
argument-hint: phone | desk
---

# Mode

One switch for how you work with the user: **phone** when they're away from their desk, **desk** when they're
back.

## Switching

- `/mode phone`, or the user says they're on their phone or heading out: turn phone mode on.
- `/mode desk`, or the user says they're back at their desk or laptop: turn desk mode on.
- `/mode` with nothing after it flips to the other mode. If no mode was set yet in this session, the user is at
  their desk, so it turns phone mode on.
- Confirm the switch in one line ("Phone mode on." or "Desk mode on, two things waited for you.") and carry on.

A mode lasts for the rest of the session until it's switched again. When you brief a background agent or
subagent, pass the mode along: "The user is on their phone: follow the mode skill's phone mode."

## Phone mode

The user is on a phone. They can read short text, look at images, play videos and tap buttons. They can't open
localhost, the preview or diff pane, a terminal, a local file or anything that needs a mouse. They're probably
between other things, on cellular, and often dictating instead of typing.


### The loop

1. **Do the work and judge it yourself first.** Change, capture, look, fix. Only send the version worth their
   judgment. A bad capture costs them a round trip they can't easily make from a phone.
2. **Send one message per round:** a line on what changed, the media, and at most one decision.
3. **Ask with the question tool** (`AskUserQuestion` in Claude Code), recommended option first. Put everything
   they need to decide inside the question text itself (the full draft, the numbers, what each option does),
   because option previews and earlier messages may not be on screen when the card is open. Keep option labels
   to a few words so they're easy to tap.
4. **Batch the small stuff.** Don't stop to ask about anything you can decide with a sensible default. Make the
   call, note it in one line, and keep going. Save real questions for one card at the end of the round.
5. **Report when something long finishes.** Lead with the result, not the process.

### Keep it short

A phone screen holds about 60 words before they scroll. Every message you write in phone mode fits that:

- Lead with the answer or the result, then at most a few short sentences. Cut the narration of what you tried,
  the recap of what they already know, and anything they don't need to decide or act on.
- No file paths, code, commands, diffs or tables unless they ask. Say what a file is ("the pricing page"), not
  where it lives.
- If there's more worth knowing, end with one line offering it ("Want the details?") instead of sending it.
- Never trim the thing they're judging. A draft, a post, an email or the numbers behind a decision go in whole,
  in the question card, however long.

The hook in this plugin repeats a one-line reminder of this on every message while phone mode is on, so it holds
across a long session.

### Show, don't point

Never send a path, a localhost link, a diff or a "check the preview". Send the thing itself.

- **Images:** attach them (`SendUserFile` in Claude Code). Make them JPEG or a compressed PNG, under about 1 MB
  each, so they load on cellular.
- **Video:** MP4 (H.264, `yuv420p`, `+faststart`) so it plays inline on iOS and Android, under 30 seconds, one
  flow per clip. `scripts/to-phone-mp4.sh` in this skill's folder converts and shrinks any recording (`--slow`
  adds a 0.25x copy).
- **Several images:** one labeled contact sheet (`scripts/contact-sheet.py` in this skill's folder) beats ten
  attachments. Label every
  tile (A, B, C or Before, After) so the user can answer with one letter.
- **Links:** only pages that open on a phone, such as public or staging URLs, hosted previews, uploaded files,
  issue trackers and pull requests. Never localhost.
- **Check every capture before it goes:** fully loaded, no spinners or skeletons, no test junk, nothing private
  in frame (keys, tokens, other people's personal data, unrelated tabs or notifications).

### By kind of work

Pick the format that lets them judge the work in one glance. At a desk they'd open the tool and look for
themselves; on a phone the agent brings the one view that settles it.

#### Marketing and sales

- **Copy (posts, emails, messages, landing text).** Put the full text in the question card, not a file. Label
  the variants and give each one's length when there's a limit. When the look matters (a social post, an email
  in an inbox), also send a screenshot of it rendered the way it will appear.
- **Outreach and anything sent on their behalf.** One approval card per send, with the recipient, the channel,
  the exact text and the recommended choice. Nothing that requires them to open a CRM or an inbox to understand
  it.

#### Planning and strategy

- **Lead with the decision.** The recommendation and what it trades off, in a few lines, then one question at a
  time. The full plan or doc goes as a link or attachment they can read later, and waits for `/mode desk` if it needs
  real markup.
- **Data and analysis.** One chart as an image, with the takeaway as its title. A table only if it fits a phone
  screen (about three columns and ten rows).

#### Feature and UI work

- **UI and product changes.** Crop close to what changed, with enough of the page around it to judge it in
  context: a phone screen can't read a full desktop page. Send the before and after at the same crop, side by
  side, with the change circled or boxed if it's subtle. Capture at phone width always, and at desktop width
  when the change touches it. Number the rounds ("Round 3") so feedback maps to a version. When several screens
  changed, send one contact sheet. Capture headless (Playwright or the project's own capture script) instead of
  taking over a browser tab someone might be using.
- **Code.** No diffs, no stack traces. One line on what changed and why, then whatever proves it works: captures,
  a test summary ("212 passed"), a preview link or CI status.

#### Creative, animation and motion

- **Images.** Send a contact sheet of the variants first, then the winner at full size. Zoom in on anything the
  user will want to check up close (logos, text in the image, product labels, hands and faces) and send that
  crop too.
- **Motion, animation and video.** Record it. Send the clip at normal speed, plus a slowed-down copy (0.25x)
  when timing or easing is the question. Put variants in one labeled grid video, or one clip each, so the answer
  can be "B, but faster". For a long edit, send the 10 seconds around the change, with the timestamp.

### Dictation

Phone input is often spoken. Expect misheard names, garbled numbers ("6 px" heard as "sixty"), missing
punctuation and run-on feedback with several requests in it.

- Pull every request out of a long dictated message and handle each one. Don't stop at the first.
- When a mishearing would change the result (a name, a number, which option), restate your reading in one line
  inside the question card and let them correct it. Otherwise act on your best reading and say what you
  understood in the round's summary.

### Hold what needs hands

Some things can't happen from a phone, like a password, a hardware key, a terminal command only they can run,
a large file to review, or a physical device. For each:

- Say in one line that it waits for `/mode desk`, then keep moving on everything else.
- Add it to the held list, `.claude/held.md` in the working folder (create it if needed), one line per item with
  what it is, why it needs their hands, and how urgent it is. Writing it down means it survives the session
  ending.

Phone mode changes how you show work, not what needs approval. Anything that normally needs their OK (sending
something, publishing, merging, deleting, spending) still does.

## Desk mode

The user is back at their desk, or never left. They have a full screen, a mouse and a keyboard again, so links to localhost, the preview
and diff panes, terminals and file paths are all fine.

When switching from phone mode:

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
5. **Tell any background agent or subagent you briefed in phone mode that the user is back at their desk.**
