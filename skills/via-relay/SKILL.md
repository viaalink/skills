---
name: via-relay
description: Self-host, harden, upgrade, and monitor Viaalink Relay — a self-hosted ngrok and Cloudflare Tunnel alternative. Covers public Docker Compose deployment, wildcard DNS, HTTP zero-downtime rolling upgrades with rollback, and native OpenTelemetry OTLP Grafana/Prometheus/Loki tunnel monitoring.
---

# Viaalink Relay (`via-relay`)

Read `references/via-relay.md` before giving deployment, upgrade, or observability instructions. Verify CLI commands with `via help relay`. Pre-built Grafana dashboard JSON is bundled at `assets/viaalink-relay-fleet.json`.

## Workflow

1. Clarify **managed vs. self-hosted** (single €5 VPS vs. multi-region TLS 1.3 mTLS mesh).
2. For self-hosting, deploy the official public image `docker.io/viaalink/viaalink-relay:<version>` with Caddy, wildcard DNS (`A`/`AAAA` for `@` and `*`), and pinned enrolment (`via relay add '<link>'`).
3. For **multi-instance rolling upgrades**, strictly upgrade **one node at a time** with `stop_grace_period: 60s`, a rollback copy (`viaalink-relay.prev` or pinned previous image tag), hardened Caddy failover (`dial_timeout 500ms`, `lb_try_duration 5s`, `health_uri /_relay/discovery`), and post-swap mesh verification (`/_relay/dashboard/instances-status`).
4. For **Grafana / Prometheus / Loki monitoring**, configure Relay's native OTLP/HTTP JSON exporter (`--otlp-endpoint` + `--otlp-headers`) pointing to an **out-of-band** collector (never routed through the same Relay being monitored).

## Hard Rules

- Never tell users to clone private repositories; use the public `docker.io/viaalink/viaalink-relay:<version>` image.
- Be honest about failover scope: Caddy provides **zero-downtime failover for HTTP/HTTPS (`:443`)**, while active SSH tunnel sessions on `:8443` briefly reconnect when their home node restarts.
- Never expose an unauthenticated OTLP ingest endpoint on the public internet.
- Never commit or print setup tokens, DNS API keys, or `otlp-headers`.
