# Viaalink Expose Reference (`via expose`)

Use this reference when a developer wants an immediate HTTPS URL for a running local service, folder, or terminal.

## Canonical Command

```bash
via expose <port> [name] [--auth=basic|none] [--server <relay>] [--domain <host>]
```

Examples:

```bash
via expose 3000
via expose 3000 myapp
via expose 5173 frontend --auth=basic
via expose 8080 api --server my-relay
```

## Safe Workspace Bootstrap

If the repository has not been initialized yet:

```bash
via init --yes
```

## Behavior & Security

- First positional argument is the local port; second is the subdomain prefix.
- Local Caddy reverse proxy starts automatically when needed.
- `--auth=basic` puts HTTP Basic Auth in front of the public route (recommended default). View credentials locally with `via expose auth` — never print them into shared chat logs or commits.
- Share a local folder behind Basic Auth: `via files tunnel <folder>`.

## Relay Selection & Enrolment

- Enrol a relay once with pinned host keys: `via relay add '<enrolment-link>'`
- Inspect enrolled relays: `via relay list` / `via relay info <name>`
- Set default relay: `via relay set <name>`

## Management Commands

- `via expose list` — active and stale exposed routes (`--prune` cleans orphans)
- `via expose stop <name|port>` — stop an exposed service
- `via expose auth` — show local Basic Auth logins
- `via urls` — show all active workspace URLs

## When to Switch to `via.yaml`

Switch to `skills/via-setup/SKILL.md` (`via.yaml` + `via net apply --caddy --tunnel`) whenever routing must be version-controlled, shared across a team, or survive restarts across multiple services.
