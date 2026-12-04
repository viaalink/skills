# Viaalink Project Config Reference (`via.yaml`)

Use this reference for durable, source-controlled routing across teams or multi-service repositories. Always check schema fields via `via schema` and validate edits with `via config validate`.

## Minimal `via.yaml`

```yaml
version: 1
project:
  name: "my-app"

features:
  auto_detect_services: true
  auto_install_binaries: true

network:
  services:
    app:
      dial: "127.0.0.1:3000"
      host: "app.localhost"
      paths: ["/"]
      public: true
      subdomain: "app"
```

## Common Service Fields

- `dial`: local upstream address and port (`127.0.0.1:3000`)
- `host`: local host-based route (`app.localhost`)
- `paths`: path prefixes (`["/"]`, `["/api"]`)
- `stripPrefix`: strip matched prefix before forwarding
- `public`: publish through the enrolled Viaalink Relay when applying tunnels
- `subdomain`: public tunnel subdomain prefix
- `description`: human-readable service label

## Reusable Module Manifest (`net.manifest.yaml`)

Use `net.manifest.yaml` inside reusable packages or modules:

```yaml
id: mymodule
name: My Module Service
description: Module-backed service
endpoint:
  url: "http://127.0.0.1:${{ env.MYMODULE_PORT }}"
  protocol: http
tunnel:
  enabled: true
  port: ${{ env.MYMODULE_PORT }}
  prefix: mymodule
  protocol: http
  publishPreferred: true
```

## Validate First, Then Apply After Confirmation

1. Validate config syntax and schema (read-only):
   ```bash
   via config validate
   ```
2. Review the `via.yaml` diff with the user and confirm which ports will be published (`public: true`).
3. Only after explicit user confirmation, apply routes and verify URLs:
   ```bash
   via net apply --caddy --tunnel
   via net urls
   ```

Because routing is driven by source-controlled `via.yaml`, edits are reversible by restoring the previous config and re-applying.

Store secrets in `via vault` (see the `via-vault` skill) or untracked `.env` files — never hardcode tokens or API keys in `via.yaml`.
