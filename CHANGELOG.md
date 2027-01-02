# What changed

## 0.2.0 (2 January 2027)

**New**
- `gatekeeper-website`: safety checks for building and launching websites.
- `gatekeeper-app`: safety checks for web, mobile, internal, AI and no-code apps.
- `gatekeeper-upload`: checks what is about to leave your computer.
- The guard now also pauses before common upload, publish and deploy commands, so expect a question before every `git push`.
- Tests for the guard in `tests/`.

**Changed**
- The plugin is now called `gatekeeper`, because Claude reserves names that start with "claude-". The repo address is the same. If you installed 0.1.0, remove it first with `claude plugin uninstall claude-gatekeeper` and `claude plugin marketplace remove claude-gatekeeper`, then install again.

**Fixed: installs the guard used to miss**
- Commands on the second or later line.
- Options before the word "install", such as `npm -g install x`.
- Downloaded scripts run with `bash <(curl ...)` or `sh -c "$(curl ...)"`.
- `curl ... > file`, `gh repo clone` and plain `yarn`.

**Fixed: false alarm**
- A harmless command is no longer stopped because its description mentions an install.

## 0.1.0 (31 December 2026)

- First version: scan, sweep, update, drill and install guard.
