---
name: via-setup
description: Generate or repair durable `via.yaml` and `net.manifest.yaml` networking configs for the Viaalink CLI (`via`). Use when the user wants source-controlled, repeatable HTTPS routing and tunnels across a team or multi-service project.
---

# Viaalink Setup (`via.yaml`)

Read `references/via-yaml.md` before editing config files. Always validate against read-only `via schema` and run `via config validate` after changes.

## Default Flow

1. **Inspect (read-only):** Review existing `via.yaml` / `net.manifest.yaml` and check local service ports.
2. **Author & validate config:** Generate or edit minimal, valid `via.yaml` (root project) or `net.manifest.yaml` (reusable module), then validate with `via config validate`.
3. **Confirm before applying:** Show the config diff and explain which routes/tunnels will be activated. Only run `via net apply --caddy --tunnel` after **explicit user confirmation** (or hand the command to the user to run directly).
4. **Verify (read-only):** Inspect active routes with `via net urls`. Changes remain source-controlled in `via.yaml` and can be reverted via git + re-apply.

## Hard Rules

- Always write `via.yaml` for new projects.
- Never invent undocumented schema keys — check `via schema` first.
- Never apply live proxy or tunnel changes (`via net apply`) without explicit user confirmation after reviewing the diff.
- Keep secrets out of `via.yaml`; use `via-vault` (`via vault`) or untracked `.env` files instead.
- Use `via-expose` instead when the user only wants a quick one-off URL.
