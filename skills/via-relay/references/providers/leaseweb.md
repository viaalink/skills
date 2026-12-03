# Leaseweb (Amsterdam AMS-01 & Global) Provider Reference

- **Best Region for EU Hub:** Amsterdam (`AMS-01` / `eu-west-3`), also Frankfurt, London, US, Singapore, Tokyo, Sydney.
- **Website:** `https://www.leaseweb.com/en/products-services/cloud/virtual-private-server`
- **Status:** **Live-verified (2026-11-30 / 2026-12-02)** — #1 value-for-money European Viaalink Relay box.

## Critical Product Split: VPS Portal (€4.99/mo) vs Public Cloud API (€25.62+/mo)

- **Do NOT order via `POST https://api.leaseweb.com/publicCloud/v1/instances` expecting the €4.99/mo box!** Leaseweb's Public Cloud API starts at `lsw.c3.large` (**€25.62/mo**, 2 vCPU / 3 GiB / 1 Gbps).
- The **€4.99/mo `VPS 1`** (`4 vCPU · 6 GiB RAM · 100 GB NVMe/SSD · 30 TB @ 10 Gbit/s`) belongs to Leaseweb's **VPS** product line and must be ordered through the **Leaseweb Customer Portal** (~3 minutes to provision; no API self-ordering for VPS 1).

## Live-Verified Hardware & Relay Benchmarks (`VPS 1`, AMS-01)

| Metric | Live Result |
| :--- | :--- |
| **Plan & Price** | `VPS 1` (4 vCPU Xeon Silver 4316, 6 GiB RAM, 100 GB NVMe/SSD, 30 TB @ 10 Gbit/s): **€6.27/mo** rolling excl. VAT observed 2026-12-03 *(€4.99/mo promo during Nov 2026 rollout)* |
| **HTTP Sustained (16 KiB)** | **`2,160 req/s`** (`433 req/s/€`, `0` 5xx through `4,000` concurrent users; peak `3,004 req/s` at 100u) |
| **WSS Concurrency** | **`3,000 / 3,000`** sockets cleanly (`3,966 / 4,000` max, ~117–129 MiB RAM at 1,000 WSS) |
| **AES-256-GCM Crypto** | **`74.26 Gbps`** headroom · **`743.4 Mbps`** sustained 1 MiB stream |
| **UDP `:3478` (WebRTC calls)** | **OPEN out of the box** |
| **Dual-Stack** | Public IPv4 + `/64` IPv6 included |

## Checkout & Bootstrap Notes

1. **B2B only:** Requires a registered business / VAT ID (individual consumers cannot complete KYC).
2. **Contract toggle gotcha:** Checkout defaults to a **1-year contract** — explicitly toggle to **Monthly (rolling)** if you want no lock-in.
3. **Payment note (observed 2026-12-03):** **Revolut iDEAL** failed in browser checkout, while **Mastercard / credit card** went through cleanly. Have a credit card or traditional bank payment method ready when ordering via the Customer Portal.
4. **API key storage:** Create an IP-restricted Customer Portal API key and store it encrypted in `via vault set leaseweb-api-key --scope relay-providers --stdin` (never in `.env` or shell history).
5. **Finding root password / SSH access in portal:** In the Customer Portal go to **Virtual Private Server → Leaseweb VPS → `<ID>` → bottom tab `Access`** (3rd tab, right of `Metrics`) for credentials/password reset, or click **Quick Actions → `Reinstall`** at the top to reinstall Ubuntu 24.04 LTS with your Ed25519 SSH key directly. Once logged in, inject `via vault get relay-ssh-pub --scope relay-providers`, disable password SSH (`PasswordAuthentication no`), install Docker + BBR sysctl, and deploy Relay + Caddy.
