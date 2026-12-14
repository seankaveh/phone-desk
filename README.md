# phone-desk

I do a lot of my work with Claude Code from my phone. I'm on the way to a meeting or at the park with my kid, the
sessions keep running on my Mac, and I drive them from the Claude app over Remote Control.

That only works if the agent knows where I am. Out of the box it'll happily send me a localhost link or a file
path, which is useless on a phone. So I wrote a small skill that works like a toggle:

- **`/mode phone`** tells every session I'm away from my desk. Results come back as close-up screenshots, short videos
  and a few lines of text, and decisions come as one-tap question cards with the recommended option first.
  Anything that needs my hands gets written down and waits.
- **`/mode desk`** ends it. The agent hands me what it held, most urgent first, and sets each item up so it takes one
  action.

It's simple, but I've tuned it around the four kinds of work I hand an agent:

- **Marketing and sales:** the full copy right in the question card, and one approval card per send.
- **Planning and strategy:** the decision and the recommendation first, the full doc later.
- **Feature and UI work:** before and after at the same crop, numbered by round, and no diffs.
- **Creative, animation and motion:** labeled contact sheets, close-ups of logos and text, and a slowed-down clip
  to judge timing.

It also expects dictation, since a lot of what I send from my phone is spoken.

## Install

As a plugin:

```
/plugin marketplace add seankaveh/phone-desk
/plugin install phone-desk@phone-desk
```

Or copy `skills/mode` into `~/.claude/skills/`.

Then type `/mode phone` when you leave your desk and `/mode desk` when you're back. `/mode` on its own flips between
them, and you can also just say "I'm on my phone" or "I'm back".

## What's inside

- `skills/mode/SKILL.md`: the switch, phone mode organized by kind of work, and the handoff back to desk mode
- `skills/mode/scripts/contact-sheet.py`: tiles images into one labeled sheet (needs Pillow)
- `skills/mode/scripts/to-phone-mp4.sh`: turns any recording into a small MP4 that plays inline on iOS (needs
  ffmpeg)
- `hooks/phone-reminder.sh`: while phone mode is on, adds a one-line reminder to every message you send (short
  answers, no paths or code, media instead of links), so the agent doesn't drift back to desk-length replies in a
  long session. The plugin wires it up for you; if you copied the skill by hand, add it as a `UserPromptSubmit`
  hook in `~/.claude/settings.json`

Held items go in `.claude/held.md` in your project, so they survive a session ending. You may want to add it to
your `.gitignore`.

Make it yours. The most useful edits are the ones about your own work: where your previews live, how you capture
your app, what you always want to see before you approve something.

The per-message reminder comes from [afkterm](https://github.com/bborn/afkterm) by Bruno Bornsztein, whose
hands-free mode adds a short-reply note to everything you say. It's a great way to run Claude Code from your phone
if you live in iTerm.

MIT licensed.
