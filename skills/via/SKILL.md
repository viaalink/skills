---
name: via
description: Route plain-language requests for the Viaalink CLI (`via`) and Viaalink Relay — a self-hosted ngrok and Cloudflare Tunnel alternative. Use when the user wants to share a local app over HTTPS, generate via.yaml or net.manifest.yaml, manage encrypted secrets with via vault, or self-host and monitor a Viaalink Relay with Grafana/OTLP.
---

# Viaalink Router (`via`)

Always use the `via` binary (Viaalink CLI 4+). Verify subcommands with read-only `via help --all` or `via help <command>` — never run `via up`, `via start`, or `via run` just to inspect help.

## If `via` Is Not Installed

When `via --version` fails, ask the user before installing, then run the official installer in their terminal and open a new one afterwards:
- macOS / Linux: `curl -fsSL https://raw.githubusercontent.com/viaalink/cli/main/install.sh | bash`
- Windows (PowerShell): `irm https://raw.githubusercontent.com/viaalink/cli/main/install.ps1 | iex`

## Route by Intent

1. **Instant public URL for a local port, folder, or terminal** -> activate `via-expose` (`../via-expose/SKILL.md`).
2. **Repeatable, source-controlled routing (`via.yaml` / `net.manifest.yaml`)** -> activate `via-setup` (`../via-setup/SKILL.md`).
3. **Self-hosted Viaalink Relay, wildcard DNS, rolling upgrades, or OpenTelemetry OTLP Grafana/Prometheus/Loki monitoring** -> activate `via-relay` (`../via-relay/SKILL.md`).
4. **Encrypted local secrets (`via vault` scopes, `run`, `inject`, `import`/`export`)** -> activate `via-vault` (`../via-vault/SKILL.md`).

## Fast Decision Rule

- One-off demo, webhook, or quick share -> `via-expose`
- Shared team repo or multi-service stack -> `via-setup`
- Own domain / self-hosted edge infrastructure -> `via-relay`
- Storing, injecting, or running commands with secrets -> `via-vault`

## Hard Rules

- **Read-only router:** Only classify intent and load the matching specialist skill here. Never modify running services, network routes, or files without explicit user confirmation inside the specialist skill.
- Translate plain language into verified commands; never ask the user to memorize CLI flags.
- Never read, print, or accept secrets, Basic Auth passwords, enrolment links, setup tokens, or private keys in agent chat.
