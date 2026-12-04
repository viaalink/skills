# Viaalink Relay Server Reference (`via-relay`)

Use this reference to self-host, harden, rolling-upgrade, and monitor **Viaalink Relay** — a self-hosted ngrok and Cloudflare Tunnel alternative with multi-region TLS 1.3 mTLS mesh failover and native OpenTelemetry (OTLP) observability.

- Architecture & requirements: https://viaalink.com/relay/how-it-works · https://viaalink.com/docs/relay/requirements
- Live 4-continent benchmarks (`2,160 req/s` & `3,000–4,000` concurrent HTTPS users on a €4.99/mo 4-vCPU VPS): https://viaalink.com/blog/2026-11-30-self-hosting-viaalink-relay-across-five-eu-providers
- Provider notes (lazy-loaded on demand): [Leaseweb (EU / Global)](providers/leaseweb.md) · [Absolute Hosting (Africa / Johannesburg)](providers/absolute-hosting.md) · [Oracle Cloud (South America / São Paulo ARM64)](providers/oracle-cloud.md)

---

## 1. Minimum Self-Hosting Requirements

- Domain with wildcard DNS (`A` / `AAAA` for `@` and `*` pointing to your server or GeoDNS pool).
- Open ports: `80/tcp` (ACME / discovery), `443/tcp` (HTTPS & WebSockets via Caddy), `8443/tcp` (SSH reverse tunnels), and for multi-instance meshes `6222/tcp` (internal NATS mTLS) + `6223/tcp` (Direct-Fiber TLS 1.3 mTLS cross-node proxy) over WireGuard or private VPC.
- Docker Engine + Docker Compose v2.

## 2. Production Docker Compose (Digest-Pinned Public Images)

> **Dependency verification:** Before deploying or upgrading, verify the target release and its checksums at `https://github.com/viaalink/relay/releases` (`sha256sum -c checksums.txt` for standalone binaries), and inspect the exact OCI manifest digest with `docker buildx imagetools inspect` so every `image:` line is pinned to an immutable `@sha256:<digest>` (never `:latest` or an unverified mutable tag).
>
> **Where this runs:** the commands in this section run **on the Linux server** that hosts the Relay (over SSH), not on your own Windows or macOS machine.
>
> **Operator confirmation:** Draft and review `compose.yaml` and `Caddyfile` first; require explicit operator confirmation (or let the operator execute the commands directly on the host) before starting, stopping, or recreating containers.

```bash
# Resolve and verify immutable image digests before editing compose.yaml
docker buildx imagetools inspect docker.io/viaalink/viaalink-relay:1.42.0
docker buildx imagetools inspect caddy:2-alpine
```

```yaml
services:
  relay:
    image: docker.io/viaalink/viaalink-relay:1.42.0@sha256:<verified-relay-digest>
    container_name: viaalink-relay
    network_mode: host
    restart: unless-stopped
    stop_grace_period: 60s
    environment:
      - POD_IP=10.99.0.1
    command: ["--config=/app/data/config.yml"]
    volumes:
      - ./data:/app/data
      - /etc/machine-id:/run/host/machine-id:ro
    # Note: Caddy's active `health_uri /_relay/discovery` probe monitors upstream readiness externally
    # without assuming wget/curl inside the minimal Relay container image.

  caddy:
    image: caddy:2-alpine@sha256:<verified-caddy-digest>
    container_name: viaalink-caddy
    network_mode: host
    restart: unless-stopped
    env_file:
      - ./caddy.env
    volumes:
      - ./caddy/Caddyfile:/etc/caddy/Caddyfile:ro
      - ./caddy-data:/data
      - ./caddy-config:/config
```

### Enrolling Developer Machines (Human-Only Step)

A relay enrolment link carries a secret setup token and pinned host keys. **Never paste the enrolment link into agent chat or let an AI agent execute `via relay add` with the token in context.** Instead, the human user runs enrolment interactively in their own local terminal:

```bash
# Run directly by the user in their own terminal (not via an AI agent)
via relay add
```

After enrolment completes, verify read-only status with `via relay list` before opening tunnels with `via expose` (see the `via-expose` skill).

---

## 3. Hardened Multi-Instance Caddy Failover

To guarantee **zero-downtime HTTP/HTTPS (`:443`) failover** during rolling upgrades, `dial_timeout` MUST be much shorter than `lb_try_duration` (otherwise one slow dial consumes the entire failover budget) and active `health_uri` checks should verify upstream readiness:

```caddyfile
example.com, *.example.com {
    reverse_proxy 10.99.0.1:8080 10.99.0.2:8080 10.99.0.3:8080 {
        lb_policy first
        lb_try_duration 5s
        lb_try_interval 500ms
        fail_duration 5s
        health_uri /_relay/discovery
        health_interval 5s
        health_timeout 2s
        transport http {
            keepalive 90s
            keepalive_idle_conns 2048
            keepalive_idle_conns_per_host 512
            dial_timeout 500ms
            response_header_timeout 30s
        }
        header_up X-Real-IP {remote_host}
        header_up X-Forwarded-Proto https
        header_up X-Forwarded-Host {host}
        header_up X-Forwarded-Port 443
    }
}
```

- **Keep `:80` `/_relay/discovery` pointed strictly at the local Relay** so GeoDNS detects real node outages. If your GeoDNS has a short health-check window, drain DNS (or expect a brief GeoDNS route shift) before restarting that node.
- **Reload Caddy without dropping TLS connections:** `docker exec viaalink-caddy caddy reload --config /etc/caddy/Caddyfile`

---

## 4. Honest Rolling-Upgrade & Rollback Runbook

### Scope of Zero-Downtime
- **HTTP/HTTPS visitors (`:443`) for tunnels homed on other mesh nodes:** True zero-downtime — `viaalink-caddy` stays running uninterrupted and fails over requests to healthy mesh peers in milliseconds.
- **SSH tunnel clients (`:8443`) & in-flight WebSockets homed on the restarting node:** Because Relay binds `:8443` directly on host networking, active SSH tunnel sessions and open WebSockets on the restarting node disconnect and automatically reconnect (to a peer or back once the node returns). Upgrade one node at a time during low-churn windows, optionally drain GeoDNS first, and set `stop_grace_period: 60s`.

### Step-by-Step Rolling Upgrade (Operator-Confirmed, Strictly 1 Node at a Time)

Every command below runs **on the Linux server** of the node being upgraded (over SSH).

> Review the target version, verified `@sha256:<digest>` (or verified binary checksum from `https://github.com/viaalink/relay/releases`), and rollback plan with the operator before running any restart command.

1. **Record rollback target & Caddy start time (read-only + backup):**
   ```bash
   CADDY_BEFORE=$(docker inspect -f '{{.State.StartedAt}}' viaalink-caddy)
   # Image deployment: record the current `@sha256:<prev-digest>`, then update `image:` in compose.yaml to the verified `@sha256:<new-digest>`
   # Staged binary deployment: verify `sha256sum -c checksums.txt`, then `cp -a /opt/viaalink-relay/bin/viaalink-relay /opt/viaalink-relay/bin/viaalink-relay.prev`
   ```
2. **Pull verified image (or stage verified binary) and recreate ONLY `relay` (never `caddy`) after operator confirmation:**
   ```bash
   docker compose pull relay
   docker compose up -d --force-recreate --no-deps relay
   ```
3. **Verify 3 gates before touching the next node:**
   - `viaalink-caddy` `StartedAt` equals `$CADDY_BEFORE` (zero TLS interruption).
   - Upgraded node returns `HTTP 200` on `/_relay/dashboard/instances-status` (via `curl --resolve "example.com:443:<ip>"`) AND reports expected `connected` mesh count (`connected == total_nodes`).
   - An untouched peer continues returning `HTTP 200`.

### One-Command Rollback
- **Image deployment:** restore the previous `@sha256:<prev-digest>` in `compose.yaml` and run `docker compose up -d --force-recreate --no-deps relay`.
- **Staged binary deployment:**
  ```bash
  cp -a /opt/viaalink-relay/bin/viaalink-relay.prev /opt/viaalink-relay/bin/viaalink-relay && \
    docker compose up -d --force-recreate --no-deps relay
  ```

---

## 5. Native OpenTelemetry (OTLP) → Grafana / Prometheus / Loki

Viaalink Relay includes a zero-dependency **OTLP/HTTP JSON** exporter (`/v1/logs` and `/v1/metrics`), keeping Relay nodes stateless while any OTLP consumer (Grafana LGTM, Prometheus + Loki, VictoriaMetrics + VictoriaLogs, OpenObserve, ClickHouse/HyperDX, SigNoz, Axiom, Datadog) stores long-term history and alerts.

### Rule: Avoid "Observability Inception" (No Fate-Sharing)
Never route a Relay installation's OTLP telemetry through the same Relay being monitored. Send OTLP to an **out-of-band** management server (separate relay, WireGuard, or direct HTTPS) or a managed OTLP endpoint. Relay's exporter is strictly non-blocking (`cap 1024`, 5s timeout) so an offline collector never stalls tunnels.

### Relay `config.yml` Keys

Inject `otlp-headers` out-of-band (for example via `via vault inject` into a `chmod 600` config file) — never commit credentials or paste them into chat:

```yaml
otlp-endpoint: "https://otlp.monitoring.example.com"  # Relay appends /v1/logs and /v1/metrics
otlp-headers: "${via://monitoring/otlp-auth-header}"  # Rendered locally via `via vault inject`; auto-masked as [REDACTED] in audit logs
otlp-logs-enabled: true
otlp-metrics-enabled: true
otlp-export-interval: "15s"
```

### Emitted Metrics & Resource Attributes
- **Resource attributes:** `service.name="viaalink-relay"`, `service.version`, `host.name`, `cloud.region`, `cloud.provider`, `service.instance.id`, `viaalink.installation.id`.
- **Host & traffic:** `viaalink.relay.cpu.percent`, `ram.percent`, `disk.percent`, `net.rx_mbps`, `net.tx_mbps`, `month.rx_gb`, `month.tx_gb`, `devices.active`, `connections.active`.
- **Geo, mesh latency & capacity:** `viaalink.relay.geo.lat`, `geo.lon`, `peer.rtt_ms` (`peer_host`, `peer_region`), `peer.distance_km`, `link.max_mbps`, `link.used_percent`, `quota.limit_tb`, `quota.used_percent`.
- **Logs:** All client IPv4/IPv6 addresses are hashed (`h:<8-hex>`) before export.

### Quick Local Stack (Grafana LGTM + `via expose`)

> **Shell:** the `docker run` example uses bash line continuations (`\`). In Windows PowerShell end those lines with a backtick (`` ` ``) instead, or put the command on one line.
>
> **Security:** Bind ports strictly to `127.0.0.1` and never expose Grafana LGTM directly on `0.0.0.0` when anonymous Admin auth is enabled — rely on `via expose --auth=basic` on a **separate** management relay for authentication. Pin `grafana/otel-lgtm` by immutable `@sha256:<digest>` (resolve via `docker buildx imagetools inspect grafana/otel-lgtm:0.11.4`) and require user confirmation before starting containers or tunnels.

```bash
docker run -d --name viaalink-relay-lgtm \
  -p 127.0.0.1:3410:3000 -p 127.0.0.1:14318:4318 \
  -e GF_USERS_DEFAULT_THEME=light \
  -e GF_AUTH_BASIC_ENABLED=false \
  -e GF_AUTH_ANONYMOUS_ENABLED=true \
  -e GF_AUTH_ANONYMOUS_ORG_ROLE=Admin \
  grafana/otel-lgtm:0.11.4@sha256:<verified-lgtm-digest>

via expose 3410 relay-grafana --server <separate-management-relay> --auth=basic
via expose 14318 relay-otlp   --server <separate-management-relay> --auth=basic
```

### Existing Prometheus + Loki + Grafana Server
1. **Prometheus (`>= 2.47` / `3.x`):** Add `--web.enable-otlp-receiver` and promote `service.name`, `service.version`, `service.instance.id`, `host.name`, `cloud.region`, `cloud.provider` under `otlp.promote_resource_attributes`.
2. **Loki (`>= 3.0`):** Accepts OTLP logs natively at `/otlp/v1/logs` (`limits_config.allow_structured_metadata: true`).
3. **Authenticated Front Door:** Put Caddy with TLS + Basic/Bearer auth in front of `/v1/metrics` -> `prometheus:9090/api/v1/otlp/v1/metrics` and `/v1/logs` -> `loki:3100/otlp/v1/logs`.
4. **Dashboard:** Import the bundled `../assets/viaalink-relay-fleet.json` (also available at `docs/grafana/viaalink-relay-fleet.json` in the repo).
