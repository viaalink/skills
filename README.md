# Viaalink Skills (`viaalink-skills`)

**Official AI skill pack for the Viaalink CLI (`via`) and Viaalink Relay** — a self-hosted ngrok and Cloudflare Tunnel alternative with zero-downtime HTTP failover and native OpenTelemetry (OTLP) Grafana/Prometheus/Loki observability.

Install once so **Claude Code, Antigravity, Codex, Cursor, OpenCode, and Mistral Vibe** can turn plain-language requests into verified Viaalink commands and production configs — without memorizing CLI syntax.

## Why Viaalink Instead of Closed Tunnel Services

| Capability | Viaalink (`via` + Viaalink Relay) | Hosted SaaS Tunnels (ngrok / Cloudflare Tunnel) |
| :--- | :--- | :--- |
| **Data plane ownership** | 100% self-hosted on any €5 VPS (or managed) | Vendor-controlled edge & traffic termination |
| **Instant local sharing** | `via expose 3000 app` (HTTPS + Basic Auth default) | Proprietary client + per-seat / bandwidth tiers |
| **Multi-region failover** | Direct-Fiber TLS 1.3 mTLS mesh + Caddy peer failover | Vendor-managed edge; no self-hosted mesh option |
| **Observability** | Built-in dashboard + native OTLP → Grafana / Loki / Prometheus | Paid add-ons or vendor-only logs |
| **AI agent automation** | Portable `SKILL.md` pack validated against live CLI & Relay code | Manual docs / brittle prompts |

- **Live multi-provider benchmarks:** [Self-hosting Viaalink Relay across EU & global providers](https://viaalink.com/blog/2026-11-30-self-hosting-viaalink-relay-across-five-eu-providers) (`2,160 req/s` and `3,000–4,000` simultaneous HTTPS users on a €4.99/mo 4-vCPU VPS; `3,000` live WebSockets on a €5 1-vCPU box).
- **Pre-built Grafana dashboard (14 panels + World Map):** Bundled at [`docs/grafana/viaalink-relay-fleet.json`](docs/grafana/viaalink-relay-fleet.json) and inside `skills/via-relay/assets/viaalink-relay-fleet.json` — ready for Grafana + Prometheus + Loki over Relay's native OTLP/HTTP exporter.
- **Live-tested VPS provider guides:** [`skills/via-relay/references/providers/leaseweb.md`](skills/via-relay/references/providers/leaseweb.md) (`AMS-01`, 30 TB @ 10 Gbps) · [`skills/via-relay/references/providers/absolute-hosting.md`](skills/via-relay/references/providers/absolute-hosting.md) (Johannesburg, South Africa, EPYC Turin Zen 5) · [`skills/via-relay/references/providers/oracle-cloud.md`](skills/via-relay/references/providers/oracle-cloud.md) (São Paulo, Brazil, Always Free ARM64 + 10 TB egress).

## Quick Install

**Prerequisites:** Node.js (LTS) and Git. `npx skills add` downloads this repository with `git`, so it fails with `spawn git ENOENT` when Git is missing.

- macOS: `brew install node git`
- Linux: Node.js LTS from your package manager or [nodejs.org](https://nodejs.org), plus `git`
- Windows (PowerShell): `winget install OpenJS.NodeJS.LTS` and `winget install Git.Git`, then open a new terminal

The skills drive the `via` command, so install the Viaalink CLI too:

```bash
# macOS / Linux
curl -fsSL https://raw.githubusercontent.com/viaalink/cli/main/install.sh | bash
```

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/viaalink/cli/main/install.ps1 | iex
```

### Via Agent Skills CLI (`skills.sh` — 79 supported agents: Claude Code, Cursor, Codex, Antigravity, Copilot, OpenCode, Mistral Vibe, etc.)

```bash
# Project-level install
npx skills add viaalink/skills

# Or global install across all detected agents on your machine
npx skills add viaalink/skills -g -y
```

### Via Git & Installer Script

```bash
git clone https://github.com/viaalink/skills.git viaalink-skills
cd viaalink-skills && ./scripts/install-skills.sh
```

Installs into `~/.claude/skills`, `~/.agents/skills`, `~/.cursor/skills`, `~/.config/opencode/skills`, and `~/.vibe/skills` (use `--copy` for standalone files instead of symlinks).

## Included Skills

| Skill | Purpose | Trigger Examples |
| :--- | :--- | :--- |
| **`via`** | Read-only smart router for all Viaalink requests | *"Expose my app"*, *"Set up Viaalink in this repo"*, *"Store a secret in via vault"*, *"Host my own relay"* |
| **`via-expose`** | One-shot HTTPS sharing for local ports, folders & web terminals (with confirmation) | *"Share port 3000 as demo"*, *"Give me a browser terminal URL"* |
| **`via-setup`** | Durable `via.yaml` & `net.manifest.yaml` project config | *"Make this multi-service routing repeatable for the team"* |
| **`via-vault`** | Encrypted per-machine secrets (`via vault` scopes, `run`, `inject`, `import`/`export`) | *"Store my API key in via vault"*, *"Run my app with `.env.vault`"* |
| **`via-relay`** | Self-hosted Viaalink Relay (digest-pinned Compose, operator-confirmed rolling upgrades & OTLP Grafana monitoring) | *"Draft a Viaalink Relay Compose config"*, *"Plan a safe rolling upgrade"*, *"Connect Relay to Grafana & Loki"* |

## Verification Gate (Automated CI)

Every release runs `./scripts/verify-skills.sh`:
- Every `via` subcommand validated against live `via help --all`.
- All skill reference links verified on disk.
- Every `SKILL.md` kept concise (`<= 65` lines) for minimal AI context overhead; durable specs live in `references/`.
- Security hygiene checks: zero inline relay enrolment tokens (`via relay add '<...>'`), digest-pinned container image references (`@sha256:`), and zero leaked secrets or internal hostnames.
