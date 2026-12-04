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
4. **Confirm before mutating or exporting:** Get explicit user confirmation before `via vault delete`, `via vault import`, `via vault export` (writes plaintext `0600` files), or `via vault inject` to disk.

## Ask the Owner for a Secret

Never ask the owner to paste a secret into chat, and never stop at "owner, run X". Instead, open a separate terminal window/tab with `via vault set`'s hidden prompt, then consume the stored secret without exposing it:

1. **Open the hidden prompt in a separate window** (`via vault set <name> --scope <scope> -d "<what>"`):
   - **macOS:** `osascript` → Terminal `do script`
   - **Linux:** new `tmux` window or `gnome-terminal`
   - **Windows:** new Windows Terminal (`wt`) tab
   - Pasting into the vault's hidden prompt is safe (outside chat and shell history); pasting into chat is not.
2. **Use it without exposing the value:** Prefer `via vault run --env-file <tpl> -- <cmd>` or `via vault inject <tpl> <out>`. When a command needs a direct argument, pass `"$(via vault get <name> -s <scope>)"` directly without echoing it — for example:
   - Owner stores `via vault set nas-relay-invite --scope mac` in the opened terminal
   - Agent runs `via relay add "$(via vault get nas-relay-invite --scope mac)"`

## Key Facts

- **Per-machine store, no built-in sync:** The default local store (`~/Library/Application Support/via/vault-store/local.json` on macOS, `~/.local/share/via/vault-store/local.json` on Linux, `%LOCALAPPDATA%\via\vault-store\local.json` on Windows) does not sync automatically. To move secrets to another machine, the only route is `via vault export` → encrypted out-of-band transfer → `via vault import` (then delete the temporary export directory).
- **Back up the identity key separately:** `~/.config/via/vault/identity` (Linux) / `~/Library/Application Support/via/vault/identity` (macOS) / `%APPDATA%\via\vault\identity` (Windows) decrypts the store; losing it makes secrets unrecoverable.

## Hard Rules

- **Never paste, echo, or capture secret values in chat, logs, or commits.**
- **Never run bare `via vault get <name>` to read a secret into agent stdout/context.** Only consume secrets via `via vault run`, `via vault inject`, or direct non-echoed command substitution `"$(via vault get <name> -s <scope>)"`.
- **Never copy `production` vault scopes to dev machines.**
- Remember `via vault run` masks plain values `>= 4` chars only — not short values or base64/URL/hex-encoded forms.
