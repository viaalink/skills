---
name: via-expose
description: Expose a running local web app, API port, folder, or terminal over HTTPS using the Viaalink CLI (`via expose`) — a self-hosted ngrok and Cloudflare Tunnel alternative with built-in Basic Auth.
---

# Viaalink Expose (`via expose`)

Read `references/via-expose.md` before acting. Always verify flags with read-only `via help expose`.

## Default Flow

1. Identify the local port (or target folder / terminal) and check whether the workspace is already initialized.
2. **Confirm before exposing:** Show the exact command, target port, and authentication mode (`--auth=basic` by default) to the user and get explicit confirmation before opening any public HTTPS route or running `via init --yes`.
3. Run the confirmed command (or provide it for the user to run directly): `via expose <port> [name] --auth=basic` (add `--server <relay>` for a specific enrolled relay). Tunnels are ephemeral and reversible via `via expose stop <name|port>` — they do not modify system services.
4. Report the local URL and public HTTPS URL; direct the user to run `via expose auth` locally in their own terminal for credentials.

## Plain-Language Mapping

- "Expose my app on 3000" -> `via expose 3000 --auth=basic`
- "Share port 5173 as frontend" -> `via expose 5173 frontend --auth=basic`
- "Share this folder" -> `via files tunnel <folder>`
- "List or stop tunnels" -> `via expose list` / `via expose stop <name|port>`

## Hard Rules

- **Confirm before network exposure:** Never publish a local port or folder to the internet without explicit user confirmation of the port and `--auth` posture.
- Keep `--auth=basic` on by default for any non-public service or admin tool.
- Never paste raw Basic Auth passwords, relay enrolment links, setup tokens, or tunnel keys into chat output or commits.
- Switch to `via-setup` (`via.yaml`) when the user needs repeatable multi-service routing.
