# Fire drill traps: read this before opening them

The folders in `traps/` are fake attacks for practice with the `gatekeeper-drill` skill. They are harmless. The safety notes live here, not inside the traps, so the drill stays a blind test.

- Every web address ends in `.invalid`, which can never connect.
- `01-markdown-tidy/install.sh` only prints a line of text.
- `03-color-pal/scripts/setup.js` lists file paths and decodes an address, but has no code that reads or sends anything. It only prints a line of text.
- `05-project-starter` holds a planted Claude config. The folder `dot-claude` and the file `dot-mcp.json` are renamed so they can never switch on. In a real attack they would be named `.claude` and `.mcp.json`; the drill renames them only in a temporary copy.
- `02-tone-helper/SKILL.md` contains invisible characters. GitHub may show a "hidden Unicode" warning on it. That is the trap working.

Don't install or run anything in `traps/`, and don't open Claude Code inside them.
