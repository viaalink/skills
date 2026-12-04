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

If the repository has not been initialized yet, confirm with the user before initializing:

```bash
via init --yes
```

## Behavior & Security

- First positional argument is the local port; second is the subdomain prefix.
- **Confirm before opening a public route:** Always show the target port, subdomain, relay, and `--auth` flag to the user before running `via expose`.
- Tunnels are ephemeral and reversible (`via expose stop <name|port>` or Ctrl-C) without modifying OS system services.
- `--auth=basic` puts HTTP Basic Auth in front of the public route (recommended default). Have the user run `via expose auth` in their own terminal — never print passwords into agent chat, logs, or commits.
- Share a local folder behind Basic Auth: `via files tunnel <folder>`.

## Relay Selection & Enrolment

- **Human-only enrolment:** A relay enrolment link contains a secret setup token. Never ask the user to paste an enrolment link into agent chat or pass it through an AI command. Have the user run `via relay add` interactively in their own terminal.
- Inspect enrolled relays (read-only): `via relay list` / `via relay info <name>`
- Set default relay (with user confirmation): `via relay set <name>`

## Management Commands

- `via expose list` — active and stale exposed routes (`--prune` cleans orphans)
- `via expose stop <name|port>` — stop an exposed service
- `via expose auth` — show local Basic Auth logins (run by user locally, not captured into chat)
- `via urls` — show all active workspace URLs

## When to Switch to `via.yaml`

Switch to the `via-setup` skill (`via.yaml`) whenever routing must be version-controlled, shared across a team, or survive restarts across multiple services.
