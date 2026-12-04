#!/usr/bin/env bash
# Install the agent skill sets globally, for claude-code and github-copilot.
#
#   bash dev-environment-vdi/linux/setup-skills.sh
#
# Lands in ~/.agents/skills/ with symlinks into ~/.claude/skills/ (Copilot reads
# the shared .agents/skills location). Keeps everything current later:
#   npx -y skills@latest update
#
# Needs Node.js 22.20+ on PATH (nvm is fine). If npm is pointed at a private
# registry that 401s, prefix the runs with npm_config_registry=https://registry.npmjs.org
set -uo pipefail

if ! command -v npx >/dev/null 2>&1; then
  echo "npx not found. Install Node.js 22.20+ first (e.g. via nvm), then re-run."
  exit 1
fi

add() {
  npx -y skills@latest add "$@" -g -a claude-code github-copilot -y
  local rc=$?
  if [ $rc -ne 0 ]; then
    echo "(that add failed, rc=$rc. Retry the same 'npx skills add' line once npm is healthy.)"
  fi
  return 0
}

# 40 skills (engineering, productivity, general, misc)
add mattpocock/skills
# writing-voice skill
add poteto/noodle -s unslop
# herdr agent skills
add herdrdev/herdr -s herdr
add smarzban/herdr-file-viewer -s herdr-file-viewer

echo
echo "done. Check: ls ~/.agents/skills/  (expect 40 + unslop + the 2 herdr skills, more is fine)"
