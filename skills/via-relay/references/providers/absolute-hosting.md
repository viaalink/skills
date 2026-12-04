# Absolute Hosting (South Africa — Johannesburg) Provider Reference

- **Region:** Africa (`af-za`, Johannesburg, South Africa — NAPAfrica peering)
- **Website:** `https://absolutehosting.co.za`
- **Pricing pages:**
  - AMD EPYC Turin Boxed Deals: `https://absolutehosting.co.za/hosting/epyc-vps-server-hosting`
  - AMD Ryzen 9900X VPS: `https://absolutehosting.co.za/hosting/ryzen-vps-server-hosting`
- **Status:** **Live-verified (2026-12-03)** on `EPYC Turin VPS Silver` (`Ubuntu 24.04.5 LTS`, Johannesburg).

## Live-Verified Hardware & Network Benchmarks (2026-12-03)

- **Provisioning time:** `< 1 minute` after Peach Payments debit/credit settlement.
- **CPU:** `2× AMD EPYC 9555` (Zen 5 Turin) with `aes`, `vaes`, `avx2`, `avx512f`, `sha_ni`.
- **AES-256-GCM crypto headroom (`openssl speed`):** **`182.7 Gbps`** single-thread / **`363.1 Gbps`** 2-thread (`16 KiB`).
- **NVMe Gen 5 direct write (`dd oflag=direct`):** **`2.2 GB/s`**.
- **UDP `:3478` (STUN / WebRTC calls through firewalls):** **OPEN out of the box** (verified end-to-end from Europe).
- **IPv6:** IPv4-only out of the box (no public IPv6 assigned by default; private `eth1` RFC1918 NIC included).
- **Global Ping RTT from Johannesburg:** Amsterdam `168.8 ms` · Nuremberg `180.7 ms` · New York `229.6 ms` · San Jose `304.4 ms` · Singapore `319.4 ms` · Sydney `416.7 ms` (intercontinental EU transfer: `129.6 Mbps` down / `87.5 Mbps` up over `164 ms` RTT).
- **First-boot SSH note:** Ubuntu 24 uses `keyboard-interactive` PAM auth on first root login before Ed25519 key injection (`ssh -o PreferredAuthentications=keyboard-interactive,password`).

## Recommended Viaalink Relay Plans

| Plan | CPU | RAM | Storage | Network | Price (excl. VAT) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **EPYC Turin VPS Silver** | 2× AMD EPYC Turin 9555 (Zen 5, VAES) | 4 GB DDR5 ECC | 50 GB PCIe 5.0 NVMe | Up to 800 Mbps · Unlimited (AUP) | **R229/mo (~€12.17/mo; R177.29 prorated = €9.42)** |
| **Ryzen VPS Silver** | 2× AMD Ryzen 9 9900X (Zen 5, VAES) | 4 GB DDR5 | 50 GB NVMe Gen 5 | Up to 800 Mbps · Unlimited (AUP) | **R219/mo (~€11.64/mo)** |

## Checkout & Bootstrap Notes

1. **OS template default:** Checkout defaults to `AlmaLinux 10`. Switch `VPS OS Template` to **Ubuntu 24** (confirmed available in checkout) so standard Docker Engine + UFW bootstrap scripts apply cleanly.
2. **SSH public key checkout gotcha (`SSH Public Key value is not valid`):** The WHMCS checkout validator only expects legacy `ssh-rsa` keys and rejects modern `ssh-ed25519` public keys. Because the `SSH Public Key` field is optional (no `*`), **leave it blank during checkout**, use a strong `via vault`-backed root password to finish provisioning, then install your Ed25519 key into `/root/.ssh/authorized_keys` on first boot and set `PasswordAuthentication no`. Set a clean FQDN hostname (for example `relay-za-jnb.example.com`).
3. **Mandatory 2FA & Peach Payments flow:** Right after order creation, the WHMCS portal logs you in and enforces mandatory Two-Factor Authentication (`Security Settings -> Click here to Enable`) before letting you access the unpaid prorated invoice (`Billing -> My Invoices`, paid via Peach Payments debit/credit; no setup fee observed). Once paid, the VPS IP appears under `Services -> My Services` within a few minutes.
4. **Zero-leak root password & SSH key workflow (`via vault`):** Never store or echo the checkout root password in plain text, notes, terminal logs, or chat. Generate and save it directly into `via vault` in your own terminal while copying it to your local clipboard for checkout:
   ```bash
   PW=$(openssl rand -base64 32 | tr -dc 'A-Za-z0-9@#%_-' | head -c 24) \
     && printf '%s' "$PW" | via vault set absolute-hosting-root-pw --scope relay-providers --stdin \
     && printf '%s' "$PW" | xclip -selection clipboard && unset PW
   ```
   Copy your dedicated Ed25519 public key into the checkout `SSH Public Key` box the same way:
   ```bash
   via vault get relay-ssh-pub --scope relay-providers | tr -d '\r\n' | xclip -selection clipboard
   ```
   On macOS use `pbcopy` instead of `xclip -selection clipboard`. On Windows (PowerShell):
   ```powershell
   $chars = [char[]]'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789@#%_-'
   $bytes = [byte[]]::new(24); [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
   $pw = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
   $OutputEncoding = [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
   $pw | via vault set absolute-hosting-root-pw --scope relay-providers --stdin
   Set-Clipboard -Value $pw; Remove-Variable pw
   (via vault get relay-ssh-pub --scope relay-providers).Trim() | Set-Clipboard
   ```
5. **Firewall & UDP :3478 check:** After provisioning, open TCP `:80`, `:443`, `:2222` (or configured `ssh-address`), `:6222/:6223` (mesh, if multi-instance), and UDP `:3478` (optional, for WebRTC calls through firewalls) in the Self-Managed Firewall and verify UDP reachability with a quick STUN probe.
6. **IPv6 check:** Plan card lists `1 Static IPv4`; verify whether IPv6 is offered or needs a support ticket if dual-stack GeoDNS is required.
