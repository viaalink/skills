---
name: via-relay
description: Self-host, harden, upgrade, and monitor Viaalink Relay — a self-hosted ngrok and Cloudflare Tunnel alternative. Covers digest-pinned Docker Compose configs, wildcard DNS, operator-confirmed HTTP zero-downtime rolling upgrades with rollback, and native OpenTelemetry OTLP Grafana/Prometheus/Loki monitoring.
---

# Viaalink Relay (`via-relay`)

Read `references/via-relay.md` before drafting deployment, upgrade, or observability plans. Verify CLI commands with read-only `via help relay`. Pre-built Grafana dashboard JSON is bundled at `assets/viaalink-relay-fleet.json`.

## Workflow (Plan First, Operator Confirms Execution)

1. Clarify **managed vs. self-hosted** (single €5 VPS vs. multi-region TLS 1.3 mTLS mesh).
2. **Draft digest-pinned configs:** Generate Compose and Caddy configs using **SHA256-digest-pinned** official images (`docker.io/viaalink/viaalink-relay:<version>@sha256:<digest>`), wildcard DNS (`A`/`AAAA` for `@` and `*`), and official checksum verification (`https://github.com/viaalink/relay/releases`).
3. **Human-only enrolment:** Instruct the user to run `via relay add` interactively in their own terminal — **never** accept or run an enrolment link or setup token inside agent chat or model context.
4. **Multi-instance rolling upgrade plan:** Draft a **one-node-at-a-time** plan with `stop_grace_period: 60s`, a rollback target (previous pinned digest or `viaalink-relay.prev`), hardened Caddy failover (`dial_timeout 500ms`, `lb_try_duration 5s`, `health_uri /_relay/discovery`), and post-swap mesh checks (`/_relay/dashboard/instances-status`). Require explicit operator confirmation before any container restart or service change.
5. **Grafana / Prometheus / Loki monitoring:** Configure Relay's native OTLP/HTTP JSON exporter (`--otlp-endpoint` + out-of-band auth headers) pointing to an **out-of-band** collector (never routed through the same Relay being monitored).

## Hard Rules

- **Verify every dependency:** Always pin container images by immutable `@sha256:<digest>` verified via `docker buildx imagetools inspect` and official release checksums (`github.com/viaalink/relay/releases`). Never tell users to clone private repositories.
- **No credentials in model context:** Never ask for, read, echo, or pass setup tokens, enrolment links, DNS API keys, or `otlp-headers` in agent chat or command arguments; store them via `via vault` or owner-only (`0600`) files.
- **Operator confirmation required:** Treat this skill as config authoring and runbook guidance; never start/restart containers, edit firewalls, or reload Caddy on a server without explicit human confirmation.
- **Honest failover scope:** Caddy provides **zero-downtime failover for HTTP/HTTPS (`:443`)**, while active SSH tunnel sessions on `:8443` briefly reconnect when their home node restarts.
- Never expose an unauthenticated OTLP ingest endpoint on the public internet.
