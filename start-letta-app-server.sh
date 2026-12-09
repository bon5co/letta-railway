#!/bin/sh
# Railway start script for the Letta App Server.
#  - refuses to start without a token, so the server is never published open
#  - keeps agent state AND the agents' workspace on the single volume Railway
#    allows per service: the volume is mounted at /root/.letta, and /workspace
#    is a link into it
#  - listens on the injected $PORT, which Railway's healthcheck dials
set -eu

port="${PORT:-4500}"
state=/root/.letta
token_file=/tmp/letta-app-server-token

if [ -z "${LETTA_APP_SERVER_TOKEN:-}" ]; then
  echo "LETTA_APP_SERVER_TOKEN is empty. The App Server gives agents shell and filesystem access, so it never starts without a token. Set it and redeploy." >&2
  exit 1
fi

umask 077
printf '%s' "$LETTA_APP_SERVER_TOKEN" > "$token_file"
umask 022

mkdir -p "$state/workspace"
if [ ! -L /workspace ]; then
  if rmdir /workspace 2>/dev/null; then
    ln -s "$state/workspace" /workspace
  fi
fi
cd "$state/workspace"

echo "letta-railway: listening on port $port, state in $state, workspace $state/workspace"

exec letta server \
  --backend "${LETTA_BACKEND:-local}" \
  --listen "ws://0.0.0.0:$port" \
  --ws-auth capability-token \
  --ws-token-file "$token_file" \
  --openai-api
