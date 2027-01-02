#!/bin/sh
# claude-gatekeeper guard
#
# Claude Code runs this just before Claude uses its shell (Bash) tool.
# It reads the command Claude is about to run (JSON on standard input).
# If that command installs or downloads something, or uploads or publishes
# something, it stops and asks YOU to confirm, and reminds Claude to run the
# matching gatekeeper check first.
#
# What it does NOT do: it reads no other files, writes nothing, never connects
# to the internet, and never blocks anything on its own. If anything goes
# wrong it stays silent (exit 0) so it can never break your session.

input=$(cat) || exit 0

# Keep only the command itself, so a description that mentions "npm install"
# does not set off the guard. If it can't be found, look at everything.
raw=$(printf '%s' "$input" | tr '\n' ' ' \
  | grep -Eo '"command"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"' | head -n 1)
[ -n "$raw" ] || raw=$input

# Tidy the text: join lines split with a backslash, turn line breaks and "&&"
# into ";", and ignore output that is thrown away (/dev/null).
raw=$(printf '%s\n' "$raw" | sed -E \
  -e 's/^"command"[[:space:]]*:[[:space:]]*"//' \
  -e 's/\\\\\\n/ /g' \
  -e 's/\|[[:space:]]*\\n/| /g' \
  -e 's/\\[nr]/ ; /g' \
  -e 's/\\t/ /g' \
  -e 's/\\"/"/g' \
  -e 's/&&/ ; /g' \
  -e 's#[0-9&]?>>?[[:space:]]*/dev/null##g' \
  -e 's#[[:space:]]-[a-zA-Z]*o[[:space:]]*/dev/null##g')
cmd=$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]')

# Building blocks for the patterns below.
S='(^|[^a-z0-9_.-])'                                   # start of a word
E='([^a-z0-9_-]|$)'                                    # end of a word
W='[[:space:]]+'                                       # a gap
O='([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*'  # options in between
C='(^|[;&|({])[[:space:]]*(sudo[[:space:]]+)?'         # start of a command
SHELLS='(sh|bash|zsh|dash|ksh|iex|invoke-expression)'
FETCH='(curl|wget|iwr|irm|invoke-webrequest|invoke-restmethod)'

has() { printf '%s' "$cmd" | grep -Eq -e "$1"; }
has_exact() { printf '%s' "$raw" | grep -Eq -e "$1"; }  # capital letters matter

# --- Coming in: installs and downloads ---
down=""
if   has "${S}${FETCH}${E}.*\\|[[:space:]]*(sudo${W})?(/[a-z/]*/)?${SHELLS}${E}" \
  || has "${S}${FETCH}${E}.*\\|[[:space:]]*(sudo${W})?(python3?|node|ruby|perl)[[:space:]]*-?[[:space:]]*(\$|[;&|\"])" \
  || has "${S}(${SHELLS}|eval|source|python3?|node)${W}[^;|]*(<\\(|\\\$\\(|\`)[[:space:]]*${FETCH}${E}"; then
  down="runs a downloaded script straight away, which runs code nobody has read"
elif has "${S}claude${W}plugins?${W}(install|update|marketplace${W}(add|update))"; then
  down="installs or updates a Claude plugin or marketplace"
elif has "${S}claude${W}mcp${W}add"; then
  down="adds an MCP server to Claude"
elif has "${S}(npm|pnpm|yarn|bun)${O}${W}(install|i|add|ci|create|dlx|exec|x|update|upgrade)${E}" \
  || has "${S}(npx|pnpx|bunx|uvx)${W}" \
  || has "${C}yarn[[:space:]]*(\$|[;&|)\"]|--)"; then
  down="installs or runs a JavaScript or Python package, which can run its own scripts"
elif has "${S}(pip3?|pipx|uv)${O}${W}(install|add|run|sync|tool${W}install)${E}"; then
  down="installs a Python package, which can run its own setup code"
elif has "${S}(brew|gem|cargo|apt|apt-get)${O}${W}(install|reinstall|upgrade)${E}" \
  || has "${S}go${W}(install|get)${W}" \
  || has "${S}(composer|poetry)${O}${W}(require|add|install)${E}"; then
  down="installs software from a package manager"
elif has "${S}git${O}${W}(clone|submodule${W}(update|add))${E}" \
  || has "${S}gh${W}(repo${W}clone|release${W}download|extension${W}install)${E}"; then
  down="downloads from a git repository"
elif has "${S}docker${W}(pull|run)${E}"; then
  down="downloads or runs a Docker image"
elif has "${S}wget${W}" \
  || has "${S}curl[^;|]*[[:space:]](-[a-z]*o|--output|--remote-name)" \
  || has "${S}curl[^;|]*>" \
  || has "${S}curl${E}[^;]*\\|[[:space:]]*(sudo${W})?(tar|bsdtar|tee|unzip|dd)${E}"; then
  down="downloads a file to this computer"
fi

# --- Going out: uploads, publishing and deploying ---
up=""
if   has "${S}git${O}${W}push${E}" \
  || has "${S}gh${W}(repo${W}create|gist${W}create|release${W}(create|upload))${E}"; then
  up="sends files to GitHub or another git server"
elif has "${S}(npm|pnpm|yarn|bun|uv|cargo|poetry)${O}${W}publish${E}" \
  || has "${S}twine${W}upload${E}" \
  || has "${S}(gem|docker)${W}push${E}"; then
  up="publishes a package that other people can download"
elif has "${S}(netlify|wrangler|firebase|vercel|fly|flyctl|surge)${W}([^;|]*${W})?(deploy|publish)${E}" \
  || has "${C}(npx${W})?(vercel|surge)[[:space:]]*(\$|[;&|)\"]|-)" \
  || has "${S}railway${W}up${E}"; then
  up="puts a website or app live"
elif has "${C}(scp|sftp)${W}" \
  || has "${C}rsync${W}[^;|]*[a-z0-9]:" \
  || has "${S}aws${W}s3${W}(cp|sync|mv)${E}" \
  || has "${S}(gsutil|gcloud${W}storage)${O}${W}(cp|rsync)${E}" \
  || has_exact "curl[^;|]*[[:space:]](-[a-zA-Z]*[TF][[:space:]]|--upload-file|--form)" \
  || has "${S}curl[^;|]*[[:space:]](-d|--data[a-z-]*)[[:space:]=]*[\"']?@"; then
  up="sends files from this computer to another one"
fi

[ -n "$down$up" ] || exit 0

reason=""; todo=""
if [ -n "$down" ]; then
  reason="this command $down"
  todo="If it has not been scanned with the gatekeeper-scan skill and approved by the user in chat, do not run it: scan first. Downloading into a new empty quarantine folder as part of that scan is allowed."
fi
if [ -n "$up" ]; then
  [ -z "$reason" ] || { reason="$reason. It also"; todo="$todo "; }
  [ -n "$down" ] && reason="$reason $up" || reason="this command $up"
  todo="${todo}If what is being sent has not been checked with the gatekeeper-upload skill and approved by the user in chat, do not run it: check first."
fi

printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Gatekeeper: %s. Approve only if Claude has checked it and you said yes, or if it is the quarantine download for a scan.","additionalContext":"Gatekeeper guard: %s. %s"}}\n' "$reason" "$reason" "$todo"
exit 0
