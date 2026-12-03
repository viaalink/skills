---
name: via-expose
description: Expose a running local web app, API port, folder, or terminal over HTTPS using the Viaalink CLI (`via expose`) — a self-hosted ngrok and Cloudflare Tunnel alternative with built-in Basic Auth.
---

# Viaalink Expose (`via expose`)

Read `../../references/via-expose.md` before acting. Always verify flags with `via help expose`.

## Default Flow

1. Identify the local port (or target folder / terminal).
2. If the project is not initialized, run `via init --yes`.
3. Run `via expose <port> [name] --auth=basic` (pass `--server <relay>` when targeting a specific enrolled relay).
4. Report the local URL and public HTTPS URL; direct the user to run `via expose auth` locally for credentials (never paste secrets into shared logs).

## Plain-Language Mapping

- "Expose my app on 3000" -> `via expose 3000`
- "Share port 5173 as frontend" -> `via expose 5173 frontend`
- "Share this folder" -> `via files tunnel <folder>`
- "List or stop tunnels" -> `via expose list` / `via expose stop <name|port>`

## Hard Rules

- Keep `--auth=basic` on by default for any non-public service or admin tool.
- Never paste raw Basic Auth passwords or tunnel keys into chat output or commits.
- Switch to `via-setup` (`via.yaml`) when the user needs repeatable multi-service routing.
