---
name: via
description: Route plain-language requests for the Viaalink CLI (`via`) and Viaalink Relay — a self-hosted ngrok and Cloudflare Tunnel alternative. Use when the user wants to share a local app over HTTPS, generate via.yaml or net.manifest.yaml, manage relays, or self-host and monitor a Viaalink Relay with Grafana/OTLP.
---

# Viaalink Router (`via`)

Always use the `via` binary (Viaalink CLI 4+). Verify subcommands with `via help --all` or `via help <command>` — never run `via up`, `via start`, or `via run` just to inspect help.

## Route by Intent

1. **Instant public URL for a local port, folder, or terminal** -> activate the `via-expose` skill (`../via-expose/SKILL.md`).
2. **Repeatable, source-controlled routing (`via.yaml` / `net.manifest.yaml`)** -> activate the `via-setup` skill (`../via-setup/SKILL.md`).
3. **Self-hosted Viaalink Relay, wildcard DNS, rolling upgrades, or OpenTelemetry OTLP Grafana/Prometheus/Loki monitoring** -> activate the `via-relay` skill (`../via-relay/SKILL.md`).

## Fast Decision Rule

- One-off demo, webhook, or quick share -> `via expose <port> [name]`
- Shared team repo or multi-service stack -> `via.yaml` + `via net apply --caddy --tunnel`
- Own domain / self-hosted edge infrastructure -> `via-relay`

## Hard Rules

- Translate plain language into verified commands; never ask the user to memorize CLI flags.
- Never print secrets, Basic Auth passwords, setup tokens, or private keys in replies.
