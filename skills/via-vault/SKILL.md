---
name: via-vault
description: Manage encrypted per-machine secrets with the Viaalink CLI (`via vault`) — scopes (`dev` vs `production`), `set`/`list`/`delete`/`import`/`export`, `via vault run` with output masking, and `via vault inject` templates without leaking secret values into chat or shell history.
---

# Viaalink Vault (`via vault`)

Read `references/via-vault.md` before acting. Always verify flags with read-only `via help vault` or `via vault <cmd> --help`.

## Default Flow

1. **Warn before running inside a git repo:** The first `via vault list` (or other `via` command) inside a git repository can append `.via/` to `.gitignore` — a tracked-file modification from a read-only command. Warn the user first (or run from outside a clean/protected repo) and check `git status` afterward.
2. **Choose the right scope:** Use `--scope <name>` (default `"default"`). Keep environments separate (e.g. `dev` vs `production`) and **never** copy `production` scopes onto developer machines.
3. **Prefer secret-free workflows:**
   - Run commands with injected env vars and output masking: `via vault run --env-file .env.vault -- <cmd>`
   - Render config templates with `${via://scope/name}` into owner-only (`0600`) files: `via vault inject <template> <output>`
   - Inspect names/descriptions only: `via vault list [--scope <scope>]`
4. **Human-only secret entry & reads:** Have the user run `via vault set <name>` (hidden prompt) or `via vault get <name>` directly in their own terminal so secret values never enter agent chat or command history.
5. **Confirm before mutating or exporting:** Get explicit user confirmation before `via vault delete`, `via vault import`, `via vault export` (writes plaintext `0600` files), or `via vault inject` to disk.

## Key Facts

- **Per-machine store, no built-in sync:** The default local store (`~/Library/Application Support/via/vault-store/local.json` on macOS, `~/.local/share/via/vault-store/local.json` on Linux) does not sync automatically. To move secrets to another machine, the only route is `via vault export` → encrypted out-of-band transfer → `via vault import` (then delete the temporary export directory).
- **Back up the identity key separately:** `~/.config/via/vault/identity` (Linux) / `~/Library/Application Support/via/vault/identity` (macOS) decrypts the store; losing it makes secrets unrecoverable.

## Hard Rules

- **Never paste, echo, or capture secret values in chat, logs, or commits.**
- **Never run `via vault get <name>` to read a secret into agent context.** Use `via vault run` or `via vault inject` instead, or let the user run `via vault get` locally.
- **Never copy `production` vault scopes to dev machines.**
- Remember `via vault run` masks plain values `>= 4` chars only — not short values or base64/URL/hex-encoded forms.
