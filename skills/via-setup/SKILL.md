---
name: via-setup
description: Generate or repair durable `via.yaml` and `net.manifest.yaml` networking configs for the Viaalink CLI (`via`). Use when the user wants source-controlled, repeatable HTTPS routing and tunnels across a team or multi-service project.
---

# Viaalink Setup (`via.yaml`)

Read `../../references/via-yaml.md` before editing config files. Always validate against `via schema` and run `via config validate` after changes.

## Default Flow

1. Inspect running services/ports or existing `via.yaml` / `net.manifest.yaml`.
2. Generate minimal, valid `via.yaml` (root project) or `net.manifest.yaml` (reusable module).
3. Validate with `via config validate`.
4. Activate routes and tunnels with `via net apply --caddy --tunnel`, then verify with `via net urls`.

## Hard Rules

- Always write `via.yaml` for new projects.
- Never invent undocumented schema keys — check `via schema` first.
- Keep secrets out of `via.yaml`; reference environment variables or `via vault` instead.
- Use `via-expose` instead when the user only wants a quick one-off URL.
