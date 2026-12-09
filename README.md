# letta-railway

[Letta](https://docs.letta.com/platform/app-server) App Server packaged for Railway. Image:
`ghcr.io/bon5co/letta-railway:0.34` (also `:latest`), built from
`ghcr.io/letta-ai/letta-code`.

The old Python Letta server (`letta/letta` up to 0.16.x, REST API on port 8283, bundled Postgres) is
end-of-life; the current `letta/letta` image is Letta Code, and its server is the App Server:
one WebSocket at `/ws`, an optional OpenAI-compatible HTTP API at `/v1`, readiness at `/readyz`.

What this wrapper adds over the image:

- **A token is mandatory.** The App Server gives agents shell and filesystem access on its host.
  The container exits unless `LETTA_APP_SERVER_TOKEN` is set, and starts the server with
  `--ws-auth capability-token`, so `/ws` and `/v1/*` both require `Authorization: Bearer TOKEN`.
- **One volume holds everything.** Railway allows one volume per service, and the App Server
  keeps state in `/root/.letta` and agents work in `/workspace`. The volume is mounted at
  `/root/.letta` and the start script links `/workspace` to `/root/.letta/workspace`.
- **The OpenAI-compatible API is on** (`--openai-api`): `GET /v1/models` lists every agent as a
  model, `POST /v1/chat/completions` and `POST /v1/responses` talk to the selected agent.
- **It rolls inside the 0.34 line.** Letta publishes only exact `0.x.y` tags, so the build resolves
  the newest `0.34.z` release and passes it as `LETTA_VERSION`. It runs on every push to `main`
  and every Monday 03:00 UTC, and never crosses to 0.35 on its own (for a 0.x project the minor is
  the breaking line).
- **It listens on `$PORT`**, which Railway's healthcheck dials.

## Variables

| Variable | Notes |
| --- | --- |
| `LETTA_APP_SERVER_TOKEN` | Required. The bearer token every client presents. |
| `ANTHROPIC_API_KEY`, `OPENAI_API_KEY` | Model provider keys for the local backend; set at least one to run agents. |
| `LETTA_BACKEND` | `local` (default, state on the volume) or `cloud` (needs `LETTA_API_KEY`). |
| `PORT` | Set by Railway. |

Build by hand: `docker build --build-arg LETTA_VERSION=0.34.98 -t letta-railway .`

Template: [Letta on Railway](https://railway.com/deploy/letta-or-just-updated-stateful-agent-ser).
