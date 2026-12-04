# Viaalink Vault Reference (`via vault`)

Use this reference to store, organize, inject, and transfer encrypted secrets with `via vault` while keeping secret values out of chat logs, git commits, and shell history.

---

## 1. Command Reference

All subcommands accept `--scope <name>` (or `-s <name>`; default is `"default"`). Secrets are referenced as `via://<scope>/<name>` (for example `via://dev/db/password`).

| Command | Purpose | Agent Guidance |
| :--- | :--- | :--- |
| `via vault list [--scope <name>]` | List secret names and descriptions (never values) | Warn about `.gitignore` `.via/` side effect in git repos (see §4) |
| `via vault get <name> [--scope <name>]` | Print a secret value to stdout | Never run bare into agent stdout/context; only pass via `"$(via vault get ...)"` directly to a consuming command without echoing (see §6) |
| `via vault set <name> [flags]` | Store or update a secret (refuses inline CLI values) | Open a separate terminal window for the owner's hidden prompt (see §6), or `--stdin` / `--file <path>` |
| `via vault delete <name> [--scope <name>]` | Permanently delete a secret | Require explicit user confirmation first |
| `via vault import <dir> [--scope <name>] [--yes\|-y]` | Import directory of secret files (`.env` becomes one secret per variable) | Require confirmation; delete plaintext source files afterward if temporary |
| `via vault export <dir> [--scope <name>]` | Export scope to owner-only plaintext files (see §2 on Windows) | Require confirmation; never export inside a git repo |
| `via vault inject <template> <output> [--scope <name>]` | Substitute `${via://scope/name}` into an owner-only file (see §2 on Windows) | Require confirmation when writing to disk; ensure `<output>` is gitignored |
| `via vault run --env-file <tpl> -- <cmd>` | Inject secrets into child process env and mask plain values in output | Preferred workflow for apps, scripts, and CI/dev commands |

### `via vault set` Options

`via vault set` rejects inline values on the command line (`via vault set name value` fails) so secrets never land in shell history:

```bash
# Hidden interactive prompt (run in user's own terminal)
via vault set db/password --scope dev --description "Local Postgres password" --category db

# Read from stdin or a file (binary files kept as-is)
via vault set tls/key --scope dev --file ./server.key --encoding base64
printf '%s' "$VALUE" | via vault set api/token --scope dev --stdin --category api --description "Dev API token"
```

```powershell
# Windows PowerShell: pipe the value; one trailing line ending is removed.
# Windows PowerShell 5.1 pipes text as ASCII by default and turns é, € or ü into "?" without
# a warning: switch the pipe to UTF-8 first (once per window).
$OutputEncoding = [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
$value | via vault set api/token --scope dev --stdin --category api --description "Dev API token"
```

### Bulk `import` and `export`

```bash
# Import a folder of files; .env files are split into one secret per variable
via vault import ./secrets --scope dev --yes

# Export a scope to owner-only files in a temporary directory outside any git repo
via vault export /tmp/via-export --scope dev
```

```powershell
# Windows
via vault export "$env:TEMP\via-export" --scope dev
```

---

## 2. Per-Machine Storage, Identity Key & No Built-In Sync

By default (`local` provider), `via vault` encrypts secrets with AES-256-GCM on the local machine only:

| Platform | Encrypted Store | Identity Key (stored separately) |
| :--- | :--- | :--- |
| **macOS** | `~/Library/Application Support/via/vault-store/local.json` | `~/Library/Application Support/via/vault/identity` |
| **Linux** | `~/.local/share/via/vault-store/local.json` | `~/.config/via/vault/identity` |
| **Windows** | `%LOCALAPPDATA%\via\vault-store\local.json` | `%APPDATA%\via\vault\identity` |

- **File protection:** on macOS and Linux both files are owner-only (`0600`), and `via` checks the identity key's mode on load. Windows has no file modes: the files take the access rules of your user profile folders (`%LOCALAPPDATA%`, `%APPDATA%`), which by default only you, SYSTEM and administrators can read. `%APPDATA%` is the *roaming* profile: on a domain with roaming profiles the identity key can be copied to other PCs you sign in to.
- **No automatic sync:** The local vault is **strictly per machine** and does not sync across devices. To move a scope to another machine, the only route is:
  1. Export the needed scope to an owner-only temporary directory outside any git repo (`via vault export <tmp-dir> --scope <scope>`).
  2. Transfer it over an encrypted, out-of-band channel (e.g., `scp` / encrypted archive — never chat or email).
  3. Import on the target machine (`via vault import <tmp-dir> --scope <scope> --yes`).
  4. Immediately shred/remove `<tmp-dir>` on both machines.
- **Back up the identity key separately:** The identity file never lives in the same directory as the store. Lose it and your encrypted vault cannot be decrypted; store a backup in a password manager or offline encrypted medium separate from `local.json` (anyone holding both files can decrypt every secret).
- *(Optional S3 provider)* If you configure an S3-compatible bucket (`via config set vault.provider s3`), only ciphertext is stored in the bucket (names remain visible); the identity key still stays strictly local and must be copied securely to each authorized machine (`chmod 600` on macOS/Linux; on Windows keep it inside your user profile).

---

## 3. Scope Hygiene (`dev` vs `production`)

- Group secrets cleanly by environment and purpose using `--scope` (for example `--scope dev`, `--scope staging`, `--scope production`, or `--scope myapp-dev`).
- **Never copy or export `production` scopes onto developer laptops or shared/untrusted machines.** Keep production credentials isolated to dedicated operator/deployment hosts or scoped CI environments.
- A project's `via.yaml` may set a default `vault.scope` for convenience, while vault provider/bucket settings remain strictly global so a cloned repository cannot redirect your vault.

---

## 4. Git Repository Side Effect (`.gitignore` `.via/`)

> **Important side effect:** Running `via vault list` (or any first `via` command) inside a git repository can append `.via/` to that repository's `.gitignore` file. Even though `via vault list` is logically read-only, it can leave a **modified tracked `.gitignore`** in `git status`.

Agent rules for git repositories:
1. **Warn the user before running `via vault list`** inside a repository that does not already ignore `.via/`.
2. If the user needs a completely untouched working tree (dirty repo, release branch, or protected checkout), run `via vault list` from outside the repo (e.g. `cd ~ && via vault list`) or ask before invoking it in-repo.
3. Run `git status` afterward if invoked inside a repo so unexpected `.gitignore` diffs are never committed by accident.

---

## 5. Real Workflows (`run` and `inject`)

### Run Commands Without Plaintext `.env` Files (`via vault run`)

Create a committable template (`.env.vault`) containing only references — never real secrets:

```dotenv
DATABASE_URL=postgres://app:${via://dev/db/password}@127.0.0.1:5432/app
STRIPE_KEY=via://dev/stripe/secret-key
```

Run your app or script with secrets injected directly into the child process environment:

```bash
via vault run --env-file .env.vault -- npm run dev
```

- **Output masking:** Plain secret values printed to stdout/stderr are replaced byte-for-byte with `***`.
- **Masking limits (know these!):** Values shorter than **4 characters** are not masked, and **encoded or transformed forms** (base64, URL-encoded, hex-encoded, or split across chunks) are not recognized. Masking guards against accidental logging, not against an untrusted command actively exfiltrating secrets.

### Render Config Templates Safely (`via vault inject`)

Use `${via://scope/name}` placeholders in a committed template file (`config.tpl`), then render to a gitignored output file:

```bash
via vault inject config.tpl config.yaml --scope dev
```

- Output files are created **owner-only** (`0600` on macOS/Linux; on Windows they take the access rules of the folder they are written to, so write them inside your user profile).
- Any unresolved `${via://...}` reference fails immediately with an error rather than writing broken config.

---

## 6. Ask the Owner for a Secret

An agent must **never ask the owner to paste a secret into chat**, and should **never stall at "owner, please run X manually"**. Instead, open a separate terminal window/tab running `via vault set`'s hidden prompt for the owner, wait for confirmation that it was saved, and then consume the secret without ever printing or capturing its value into agent context.

### Step 1: Open the Hidden Prompt in a Separate Terminal

Pasting into `via vault set`'s hidden prompt is safe (no echo, no shell history, invisible to the AI model); pasting into chat is not.

- **macOS (`osascript` → Terminal `do script`):**
  ```bash
  osascript -e 'tell application "Terminal" to do script "via vault set <name> --scope <scope> -d \"<what>\""'
  ```
- **Linux (`tmux` window or `gnome-terminal`):**
  ```bash
  tmux new-window -n "vault-set" 'via vault set <name> --scope <scope> -d "<what>"'
  # Desktop Linux (outside tmux):
  gnome-terminal -- bash -c 'via vault set <name> --scope <scope> -d "<what>"'
  ```
- **Windows (Windows Terminal `wt` tab):** use `pwsh` when PowerShell 7 is installed, else the built-in `powershell` (a clean Windows 11 has only that one):
  ```powershell
  $ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { "pwsh" } else { "powershell" }
  wt -w 0 new-tab --title "vault-set" -- $ps -NoExit -Command 'via vault set <name> --scope <scope> -d ''<what>'''
  # Without Windows Terminal: a new PowerShell window
  Start-Process $ps -ArgumentList '-NoExit','-Command','via vault set <name> --scope <scope> -d ''<what>'''
  ```

### Step 2: Use the Secret Without Exposing It

Once the owner finishes entering the secret:
- Prefer **`via vault run --env-file <tpl> -- <cmd>`** (injects into child env + masks plain values in output) or **`via vault inject <tpl> <out>`** (`0600` output file).
- When a CLI command requires the value directly as an argument, use command substitution `"$(via vault get <name> -s <scope>)"` directly — **never** `echo`, log, or print the output of `via vault get`.

### End-to-End Example (Relay Enrolment Invite)

```bash
# macOS / Linux
# 1. Open a separate terminal window so the owner pastes into the hidden prompt (macOS example):
osascript -e 'tell application "Terminal" to do script "via vault set nas-relay-invite --scope mac -d \"NAS relay enrolment link\""'

# 2. After the owner saves it, enrol directly without exposing the token in chat or stdout:
via relay add "$(via vault get nas-relay-invite --scope mac)"
```

```powershell
# Windows
# 1. Open a separate window for the hidden prompt:
$ps = if (Get-Command pwsh -ErrorAction SilentlyContinue) { "pwsh" } else { "powershell" }
wt -w 0 new-tab --title "vault-set" -- $ps -NoExit -Command 'via vault set nas-relay-invite --scope win -d ''NAS relay enrolment link'''

# 2. After the owner saves it, enrol without printing the token:
via relay add (via vault get nas-relay-invite --scope win)
```

---

## 7. Hard Security Rules

1. **Never ask the owner to paste secret values into chat, PRs, issues, or commits.**
2. **Never run bare `via vault get <name>` into agent stdout/context** — consume secrets only via `via vault run`, `via vault inject`, or non-echoed direct command substitution `"$(via vault get <name> -s <scope>)"`.
3. **Never pass literal secret values as CLI arguments** (`via vault set` rejects them by design).
4. **Always confirm destructive or plaintext-creating actions** (`delete`, `export`, `import`, `inject` to disk) with the user first.
