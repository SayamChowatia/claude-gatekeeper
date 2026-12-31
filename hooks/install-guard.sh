#!/bin/sh
# claude-gatekeeper install guard
#
# Claude Code runs this just before Claude uses its shell (Bash) tool.
# It reads the command Claude is about to run (JSON on standard input).
# If that command installs or downloads something, it stops and asks YOU to
# confirm, and reminds Claude to scan it first with gatekeeper-scan.
#
# What it does NOT do: it reads no other files, writes nothing, never connects
# to the internet, and never blocks anything on its own. If anything goes
# wrong it stays silent (exit 0) so it can never break your session.

input=$(cat) || exit 0
cmd=$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')

# Word edge: start of text, or a character that cannot be part of a command name.
S='(^|[^a-z0-9_.-])'
W='[[:space:]]+'

has() { printf '%s' "$cmd" | grep -Eq "$1"; }

reason=""
if   has "(curl|wget|iwr|irm|invoke-webrequest|invoke-restmethod)[^|]*\\|${W}?(sudo${W})?(sh|bash|zsh|dash|python3?|node|iex|invoke-expression)([^a-z0-9]|\$)"; then
  reason="pipes a downloaded script straight into a shell, which runs code nobody has read"
elif has "${S}claude${W}plugins?${W}(install|update|marketplace${W}(add|update))"; then
  reason="installs or updates a Claude plugin or marketplace"
elif has "${S}claude${W}mcp${W}add"; then
  reason="adds an MCP server to Claude"
elif has "${S}(npm|pnpm|yarn|bun)${W}(install|i|add|ci|create|dlx|exec|x|update|upgrade)([^a-z0-9]|\$)" \
  || has "${S}(npx|pnpx|bunx|uvx)${W}"; then
  reason="installs or runs a JavaScript package, which can run its own scripts"
elif has "${S}(pip3?|pipx|uv)${W}(install|add|run|sync|tool${W}install)([^a-z0-9]|\$)" \
  || has "${S}python3?${W}-m${W}pip${W}install"; then
  reason="installs a Python package, which can run its own setup code"
elif has "${S}(brew|gem|cargo)${W}(install|reinstall|upgrade)([^a-z0-9]|\$)" \
  || has "${S}go${W}(install|get)${W}" \
  || has "${S}(composer|poetry)${W}(require|add|install)([^a-z0-9]|\$)"; then
  reason="installs software from a package manager"
elif has "${S}git${W}(-c${W}[^[:space:]]+${W})*(clone|submodule${W}update)([^a-z0-9]|\$)"; then
  reason="downloads a git repository"
elif has "${S}docker${W}(pull|run)([^a-z0-9]|\$)"; then
  reason="downloads or runs a Docker image"
elif has "${S}wget${W}" \
  || has "${S}curl[^;&|]*[[:space:]](-[a-z]*o|--output|--remote-name)"; then
  reason="downloads a file to this computer"
fi

[ -n "$reason" ] || exit 0

printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Gatekeeper: this command %s. Approve only if it was scanned with gatekeeper-scan and you said yes, or if it is the quarantine download for a scan.","additionalContext":"Gatekeeper install guard: this command %s. If it has not been scanned with the gatekeeper-scan skill and approved by the user in chat, do not run it: scan first. Downloading into a new empty quarantine folder as part of that scan is allowed."}}\n' "$reason" "$reason"
exit 0
