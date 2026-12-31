# claude-gatekeeper

**Claude as your first line of defence.** Before anything from the internet gets onto your computer or into Claude, whether a GitHub repo, an npm or pip package, a Claude plugin, a skill or an MCP server, gatekeeper has Claude scan it and tell you in plain language whether it is safe to try.

It watches for two kinds of harm:

- **Harm to your computer and accounts:** stealing passwords, keys or tokens, deleting files, sending your data somewhere.
- **Harm through the AI:** hidden instructions that try to make Claude skip checks, keep secrets from you or run things without asking.

Every check ends with one verdict: **SAFE TO TRY**, **CAUTION** or **BLOCK**, with the reasons, the exact version checked and what was not checked.

> No scanner can promise something is 100% safe, and gatekeeper does not. It is a strong first layer, not antivirus. Keep your computer updated and use common sense too.

## What's inside

| Part | What it does | When it runs |
|------|--------------|--------------|
| `gatekeeper-scan` (skill) | Downloads the thing into an empty quarantine folder, reads it without running it, and gives a verdict. | Automatically, whenever you ask Claude to install, use or check something from outside, or paste a link. |
| Install guard (hook) | Pauses Claude just before it runs an install or download command (`npm install`, `pip install`, `git clone`, `curl … \| sh`, `claude plugin install` and more) and asks you to confirm. Catches installs even when Claude forgets to scan. | Before every shell command Claude runs. It only looks at the command text. |
| `gatekeeper-sweep` (skill) | Looks back at everything you already have: skills, plugins, MCP servers, hooks, global packages. Each item gets a quick verdict. | When you ask, for example "sweep my setup". |
| `gatekeeper-update` (skill) | Before an update, compares the new version with the one you approved and checks only what changed, to catch projects that turn bad later. | When you are about to update something, or ask "is it safe to update X?". |
| `gatekeeper-drill` (skill) | A fire drill: six harmless practice projects, five with a hidden trap and one clean, then a score card showing what Claude caught. | When you type `/claude-gatekeeper:gatekeeper-drill`. |
| Ledger | A plain list at `~/.claude/gatekeeper/ledger.md` of everything checked: version, verdict and whether you installed it. | Updated after each scan you decide on. |

## Install (Claude Code)

First, check gatekeeper itself. Ask Claude to read this repo before you install it. A security tool you install without reading is a bad start.

Then, in a terminal:

```bash
claude plugin marketplace add SayamChowatia/claude-gatekeeper
```

```bash
claude plugin install claude-gatekeeper@claude-gatekeeper
```

Start a new Claude Code session. To test it, paste any GitHub link and ask "is this safe?".

### Claude.ai or Claude Desktop (skills only)

Download the repo, zip each folder inside `skills/` on its own, and upload them under Settings, then Capabilities, then Skills. The install guard needs Claude Code, so on Claude.ai the scan relies on Claude choosing to use the skill.

## What gatekeeper itself can access

It would be odd for a security tool to hide this, so here it is.

- **Skills:** plain text instructions. They contain no code.
- **Install guard** (`hooks/install-guard.sh`, about 60 lines, easy to read): reads the command Claude is about to run, and if it installs or downloads something, asks you to confirm. It reads no files, writes nothing, never connects to the internet, and never blocks anything on its own.
- **Ledger:** written to `~/.claude/gatekeeper/ledger.md` only. Never contains secrets.
- **No telemetry.** Nothing is sent anywhere.

## The fire drill folder will look alarming. That's expected.

`fire-drill/traps/` holds fake attacks for practice, so other scanners, including gatekeeper itself, will flag them. The full safety notes are in [`fire-drill/README.md`](fire-drill/README.md), kept outside the traps so the drill stays blind. In short, they are harmless:

- every web address ends in `.invalid`, which can never connect
- the code that would steal data is deliberately missing
- planted Claude config files are renamed (`dot-claude`, `dot-mcp.json`) so they can never switch on

GitHub may show a "hidden Unicode" warning on one of them. That is the trap working.

For the fairest result, run the drill in a fresh session.

## Remove

```bash
claude plugin uninstall claude-gatekeeper
```

```bash
claude plugin marketplace remove claude-gatekeeper
```

Your ledger stays at `~/.claude/gatekeeper/`. Move that folder to the Trash if you don't want it.

## Limits, honestly

- A skill is instructions. Claude usually follows them but can miss things, and a clever enough attack may get past.
- The install guard spots common install and download commands by their text. A command written in an unusual way can slip past it.
- It checks the version it scanned. Updates need a new check (that's what `gatekeeper-update` is for).
- It is not a replacement for antivirus, system updates or your own judgement.

## Licence

MIT
