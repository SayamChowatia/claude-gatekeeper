# claude-gatekeeper

**Claude as your first line of defence.** Before anything from the internet gets onto your computer or into Claude, whether a GitHub repo, an npm or pip package, a Claude plugin, a skill or an MCP server, gatekeeper has Claude scan it and tell you in plain language whether it is safe to try. It also checks what goes the other way: files you upload, and the websites and apps you build.

It watches for two kinds of harm:

- **Harm to your computer and accounts:** stealing passwords, keys or tokens, deleting files, sending your data somewhere.
- **Harm through the AI:** hidden instructions that try to make Claude skip checks, keep secrets from you or run things without asking.

Every check ends with one clear verdict, the reasons, and what was not checked:

| You are about to | Verdicts |
|------------------|----------|
| Download or install something | SAFE TO TRY, CAUTION, BLOCK |
| Upload, share or publish something | SAFE TO SEND, CLEAN FIRST, DO NOT SEND |
| Launch a website or app | READY, FIX FIRST, DO NOT LAUNCH |

> No scanner can promise something is 100% safe, and gatekeeper does not. It is a strong first layer, not antivirus. Keep your computer updated and use common sense too.

## What's inside

| Part | What it does | When it runs |
|------|--------------|--------------|
| `gatekeeper-scan` (skill) | Downloads the thing into an empty quarantine folder, reads it without running it, and gives a verdict. | Automatically, whenever you ask Claude to install, use or check something from outside, or paste a link. |
| `gatekeeper-upload` (skill) | Checks exactly what is leaving, where it is going and who can see it. Looks for keys, customer details, prices and hidden file information. | Before you push to GitHub, publish, deploy, or send files out. |
| `gatekeeper-website` (skill) | Builds the right protections into a website and checks it before launch: secure address, leaked files, forms, plugins, backups. | When you build, change or launch a website. |
| `gatekeeper-app` (skill) | Checks who can see what, logins, keys, uploads, payments, AI features, mobile and no-code apps. | When you plan, build or launch an app or internal tool. |
| Guard (hook) | Pauses Claude just before it runs a common install or download command (`npm install`, `pip install`, `git clone`, `curl … \| sh` and more) or upload command (`git push`, `npm publish`, `vercel`, `scp` and more), and asks you to confirm. Catches them even when Claude forgets to check. | Before every shell command Claude runs. It only looks at the command text. |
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

Start a new Claude Code session. To test it, paste any GitHub link and ask "is this safe?". You can also try "is my website ready to go live?" or "check this before I upload it".

### Claude.ai or Claude Desktop (skills only)

Download the repo, zip each folder inside `skills/` on its own, and upload them under Settings, then Capabilities, then Skills. The guard needs Claude Code, so on Claude.ai the checks rely on Claude choosing to use the skills.

## What gatekeeper itself can access

It would be odd for a security tool to hide this, so here it is.

- **Skills:** plain text instructions. They contain no programs, only a few example commands.
- **Guard** (`hooks/install-guard.sh`, about 115 lines): reads the command Claude is about to run, and if it installs, downloads or uploads something, asks you to confirm. It reads no files, writes nothing, never connects to the internet, and never blocks anything on its own.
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
- The guard spots common install, download and upload commands by their text. A command written in an unusual way can slip past it, and it may ask about a harmless command that only mentions one.
- The guard sees only shell commands. Uploads made through a browser or a connected app are not caught by it.
- The website and app checks find common mistakes. They don't replace a professional security test for apps that hold sensitive data or take payments.
- It checks the version it scanned. Updates need a new check (that's what `gatekeeper-update` is for).
- It is not a replacement for antivirus, system updates or your own judgement.

## Test the guard

```bash
sh tests/install-guard.test.sh
```

It passes sample commands to the guard as text. Nothing is installed or sent.

## Credits

Some ideas in the website, app and upload checks came from the security skills in [ECC](https://github.com/affaan-m/ECC) by Affaan Mustafa (MIT licence), rewritten here in plain language.

## Licence

MIT
