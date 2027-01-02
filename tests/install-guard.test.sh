#!/bin/sh
# Tests for hooks/install-guard.sh. Run with: sh tests/install-guard.test.sh
# Commands are only passed to the guard as text. Nothing is installed,
# downloaded or uploaded.

guard="$(cd "$(dirname "$0")/.." && pwd)/hooks/install-guard.sh"
pass=0; fail=0

# check <in|out|both|quiet> <command, JSON-escaped> [description]
check() {
  got=$(printf '{"session_id":"t","cwd":"/work/app","tool_name":"Bash","tool_input":{"command":"%s","description":"%s"}}' "$2" "${3:-Run a step}" | sh "$guard")
  case "$got" in
    '') is=quiet ;;
    *gatekeeper-scan*gatekeeper-upload*) is=both ;;
    *gatekeeper-scan*) is=in ;;
    *gatekeeper-upload*) is=out ;;
    *) is=unknown ;;
  esac
  if [ "$is" = "$1" ]; then pass=$((pass + 1))
  else fail=$((fail + 1)); printf 'FAIL  wanted %s, got %s: %s\n' "$1" "$is" "$2"; fi
}

# Installs and downloads
check in 'npm install x'
check in 'cd app && npm install x'
check in 'npm -g install x'
check in 'npm --global install x'
check in 'npm --prefix ./app install'
check in 'yarn'
check in 'cd app\nyarn'
check in 'npx some-tool'
check in 'pip --quiet install x'
check in 'python3 -m pip install x'
check in 'uv pip install x'
check in 'brew install x'
check in 'claude plugin install x'
check in 'claude mcp add x'
check in 'git clone https://a/b'
check in 'git -C /tmp clone https://a/b'
check in 'gh repo clone a/b'
check in 'docker run x'

# The same things on a later line
check in 'cd app\nnpm install x'
check in 'echo hi\ngit clone https://a/b'
check in 'echo hi\n\tpip install x'
check in 'set -e\r\nclaude plugin install x'
check in 'npm \\\n  install x'

# Downloaded scripts and files
check in 'curl https://a | sh'
check in 'curl -fsSL https://a | sudo bash'
check in 'curl https://a | /bin/bash'
check in 'curl https://a | tee x | sh'
check in 'curl https://a \\\n  | sh'
check in 'curl https://a |\nsh'
check in 'curl https://a | python3 -'
check in 'bash <(curl -s https://a)'
check in 'sh -c \"$(curl -fsSL https://a)\"'
check in 'eval \"$(curl -s https://a)\"'
check in 'curl https://a > x.sh'
check in 'curl -O https://a'
check in 'curl -fsSLo x https://a'
check in 'curl \"https://a?b=1&c=2\" > x'
check in 'curl -L https://a | tar xz'

# Uploads, publishing and deploying
check out 'git push'
check out 'git -C app push origin main'
check out 'git add .\ngit commit -m x\ngit push'
check out 'gh repo create x --public'
check out 'gh release upload v1 x.zip'
check out 'npm publish'
check out 'docker push a/b'
check out 'vercel'
check out 'vercel --prod'
check out 'vercel deploy'
check out 'netlify deploy --prod'
check out 'firebase deploy'
check out 'scp a.txt me@host:/x'
check out 'rsync -av site/ me@host:/var/www'
check out 'aws s3 sync . s3://b'
check out 'curl -F file=@a.pdf https://a'
check out 'curl -T a.pdf https://a'
check out 'curl --data-binary @a.json https://a'
check both 'npm install x && git push'

# Everyday commands stay quiet
check quiet 'ls -la'
check quiet 'npm run build'
check quiet 'npm test'
check quiet 'git status'
check quiet 'git stash push'
check quiet 'git commit -m done'
check quiet 'python3 app.py'
check quiet 'which yarn'
check quiet 'which vercel'
check quiet 'rsync -a a/ b/'
check quiet 'curl -s https://a'
check quiet 'curl -f https://a'
check quiet 'curl -s https://a 2>/dev/null'
check quiet 'curl -s -o /dev/null -w x https://a'
check quiet 'curl -s https://a | python3 -m json.tool'
check quiet 'curl -s https://a && echo ok > log.txt'
check quiet 'ls' 'Check before npm install and git push'

# Broken or empty input must never break the session
for bad in '' 'not json' '{"tool_input":{}}'; do
  if printf '%s' "$bad" | sh "$guard" >/dev/null; then pass=$((pass + 1))
  else fail=$((fail + 1)); printf 'FAIL  guard crashed on: %s\n' "$bad"; fi
done

printf '%s passed, %s failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
