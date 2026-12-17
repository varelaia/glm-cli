#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cat > "$work/claude" <<'MOCK'
#!/bin/sh
test -z "${ANTHROPIC_API_KEY+x}${CLAUDE_CODE_OAUTH_TOKEN+x}" &&
test "$ANTHROPIC_AUTH_TOKEN" = ficticia &&
test "$ANTHROPIC_DEFAULT_SONNET_MODEL" = "$ANTHROPIC_MODEL" &&
test "$ANTHROPIC_DEFAULT_OPUS_MODEL" = "$ANTHROPIC_MODEL" &&
test "$1" = 'dos palabras' || exit 1
printf '%s\n' "$ANTHROPIC_MODEL"
MOCK
chmod +x "$work/claude"
export HOME="$work" PATH="$work:$PATH" ZAI_API_KEY=ficticia ANTHROPIC_API_KEY=heredada CLAUDE_CODE_OAUTH_TOKEN=heredado
unset GLM_MODEL
[[ $("$repo/bin/glm" 'dos palabras') == 'glm-5.2[1m]' ]]
[[ $("$repo/bin/glmf" 'dos palabras') == glm-5-turbo ]]
[[ $("$repo/bin/glm54" 'dos palabras') == glm-5.4 ]]
[[ $(GLM_MODEL=alterno "$repo/bin/glm" 'dos palabras') == alterno ]]
