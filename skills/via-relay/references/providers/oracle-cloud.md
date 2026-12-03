# Oracle Cloud Infrastructure (OCI) — South America (São Paulo) & Always Free ARM64 Guide

Live-tested **2026-12-03** for deploying a **Viaalink Relay** server on **Ubuntu 24.04 LTS (`aarch64` / ARM64)** in **Brazil East (`sa-saopaulo-1`)**.

## Verified Specs & Live Benchmarks

- **Shape:** `VM.Standard.A1.Flex` (**2 OCPU Ampere Altra Neoverse-N1 ARM64**, 12 GB RAM, 50 GB boot volume, **2 Gbps** port, **10 TB/month free outbound data**, native dual-stack IPv4 + IPv6 `/64`)
- **Monthly Cost:** **€0.00/mo** under OCI Always Free in your tenancy's **Home Region** (staying strictly inside `<= 2 OCPU / 12 GB` = max `1,488 OCPU-hrs / 8,928 GB-hrs` in a 31-day month, `<= 200 GB` block storage, and `<= 10 TB/mo` egress).
  - Set `monthly-quota-tb: 9` in Relay's `config.yml` and create an OCI **€1 monthly Budget Alert** (`0.50 EUR` actual threshold) so spend never silently crosses Always Free limits.
- **CPU Crypto (`openssl speed -evp aes-256-gcm`):** **`19.1 Gbps`** 1-thread / **`38.2 Gbps`** 2-thread (hardware ARMv8 `aes` + `pmull` extensions — 19× the 2 Gbps NIC).
- **Boot Volume Direct Write (`oflag=direct`):** **`53.5 MB/s`** (OCI paravirtualized Always Free boot volume — fine for Relay's lightweight config/state).
- **UDP `:3478` (Calls / STUN):** **Verified OPEN** from Europe once VCN Security List and OS `iptables` are configured.
- **Global RTT from São Paulo:** New York `111 ms` · San Jose `170 ms` · Amsterdam `186–189 ms` · Nuremberg `201 ms` · Sydney `307 ms` · Singapore `328 ms` · Johannesburg `351 ms`.

## Critical OCI Gotchas (Observed Live)

1. **Free Tier `A1.Flex` `Out of host capacity` → Upgrade to Pay As You Go:**
   - Standard Free Tier accounts hit `HTTP 500: Out of host capacity` on `VM.Standard.A1.Flex` in `sa-saopaulo-1`.
   - Upgrading to **Pay As You Go** unlocks the paid capacity pool immediately while keeping Always Free resources at **€0.00/mo** in your Home Region.
   - **Billing heads-up:** Oracle performs temporary card pre-authorizations (~$1 / €0.93 at signup and ~$100 / €93 on Pay As You Go upgrade) that are **not** captured and automatically reverse/cancel on your card without appearing in Oracle Payment History.
2. **Home Region Rule:** Always Free `VM.Standard.A1.Flex` only counts as free in your tenancy's designated **Home Region** (`sa-saopaulo-1` if selected at signup).
3. **Ubuntu `iptables` `REJECT` Trap:**
   - OCI's Canonical Ubuntu 24.04 image ships with a pre-installed `INPUT -j REJECT --reject-with icmp-host-prohibited` rule that silently blocks `80/tcp`, `443/tcp`, `8443/tcp`, `3478/udp`, and `51820/udp` **even after you open them in the OCI VCN Security List**.
   - Flush the legacy `INPUT` chain, back up `/etc/iptables/rules.v4`, and replace it with clean `ufw` rules (allowing `22/tcp`, `80/tcp`, `443/tcp`, `8443/tcp`, `3478/udp`, `51820/udp`, plus `wg0` for mesh peers).
4. **1:1 NAT Public IP — Do NOT `bind <public-ip>` in Caddyfile:**
   - On OCI, the VM interface holds only the private IPv4 (e.g. `10.42.1.26`) plus the global IPv6 address; OCI NATs the public IPv4 to the private IPv4.
   - Do **not** put `bind <public-ipv4>` in `Caddyfile` (Caddy will fail with `cannot assign requested address`); let Caddy listen on `:80` and `:443` across all interfaces.
5. **ARM64 Images & Binaries:**
   - `docker.io/viaalink/viaalink-relay` publishes multi-arch (`linux/amd64` + `linux/arm64`) images, and `viaalink/relay-nightly` publishes `linux-arm64.tar.gz` binaries.
   - Default SSH login user on OCI Ubuntu images is `ubuntu` (key-only).

## Required OCI VCN Security List Ingress Rules (`0.0.0.0/0` & `::/0`)

| Protocol | Port | Purpose |
| :--- | :--- | :--- |
| TCP | `22` | SSH administration |
| TCP | `80` | HTTP healthcheck / redirect |
| TCP | `443` | Public HTTPS Relay & Caddy failover |
| TCP | `8443` | Viaalink Relay SSH tunnel port |
| UDP | `3478` | STUN / calls |
| UDP | `51820` | WireGuard private mesh (multi-region only) |
