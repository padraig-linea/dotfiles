# dotfiles

Personal config for Git Bash + Neovim + VS Code, managed with [chezmoi](https://www.chezmoi.io/)
so it can be restored on a new machine — Windows or Linux — without redoing everything by hand.

> **History note (2026-07-10):** this repo used to be managed via the git "bare-repo trick"
> (a bare repo at `~/.dotfiles` with `--work-tree=$HOME`, tracking real files in place). That
> approach couldn't express "same config, different path per OS" (Neovim wants
> `~/AppData/Local/nvim` on Windows but `~/.config/nvim` on Linux), so it was migrated to
> chezmoi. `~/.dotfiles` still exists on the original machine but is retired — don't run any
> `dotfiles` commands against it again.

This file itself is source-only documentation — it's excluded from deployment (see
`.chezmoiignore`), so it won't clutter `~/README.md` on machines this gets applied to.

## The confusing part, explained simply

chezmoi doesn't track your real files directly. Instead, this repo (the "source state") holds
a *managed representation* of each file, and `chezmoi apply` renders/copies that into its real
location under `$HOME`. A few naming rules control where each file ends up:
- a `dot_` prefix on a name becomes a leading dot: `dot_bashrc` → `~/.bashrc`
- a `.tmpl` suffix means the file's *content* is a template, evaluated at apply time
- each path segment is handled independently: `dot_config/nvim/init.lua` → `~/.config/nvim/init.lua`

Practically, this means `chezmoi apply` is a one-way copy from this repo into `$HOME`, not a
symlink — edit the source (or run `chezmoi add <file>` after editing the real file), then
`chezmoi apply` to push it back out.

## The other confusing part: why some files exist twice

chezmoi has no way to say "put this same content at a different absolute path depending on the
OS" (it's a known, currently unimplemented gap — see
[chezmoi issue #2273](https://github.com/twpayne/chezmoi/issues/2273)). Neovim and VS Code
both need genuinely different target paths on Windows vs. Linux, so those configs use this
pattern instead:
- the real content lives once, under `.chezmoitemplates/` (e.g. `.chezmoitemplates/nvim/init.lua`)
- a thin one-line wrapper file exists at **both** possible target paths — e.g.
  `dot_config/nvim/init.lua.tmpl` **and** `AppData/Local/nvim/init.lua.tmpl` — each containing
  just `{{- template "nvim/init.lua" . -}}`
- `.chezmoiignore` excludes whichever one of the pair doesn't match the current machine's OS,
  via `{{ if eq .chezmoi.os "windows" }}...{{ end }}`

So: **to edit Neovim or VS Code config, always edit the file under `.chezmoitemplates/`**, never
the wrapper files under `dot_config/` or `AppData/` — those are just plumbing.

## Making changes after the initial setup

chezmoi never watches for changes. Nothing moves between `$HOME` and the source directory
until you explicitly run a command, and which direction you go depends on where you edited.

**Edited a live file directly** (e.g. opened `~/.bashrc` in an editor)?
```bash
chezmoi add ~/.bashrc
```
reads the live file and overwrites its source-state copy with it. `chezmoi re-add` does this
in bulk for every tracked file that's drifted from source, if you've made several live edits.

**Edited the source directly** (e.g. `chezmoi cd`, then edit `dot_bashrc`)?
```bash
chezmoi apply
```
pushes it back out to `$HOME`.

**Important exception — Neovim and VS Code settings.** These are templated (see above), so
never edit the *deployed* file and run `chezmoi add` on it — that overwrites the one-line
`.tmpl` wrapper with your raw file content, destroying the `{{- template ... -}}` reference and
breaking the link between the two OS-specific copies. Always edit the canonical file under
`.chezmoitemplates/nvim/...` or `.chezmoitemplates/vscode-settings.json` directly, then
`chezmoi apply` to deploy it.

**Already edited a live Neovim/VS Code file before realizing this?** Copy it back into its
canonical template — since the `.tmpl` wrapper does nothing but include the template verbatim,
the two should be identical:
```bash
cp ~/AppData/Local/nvim/init.lua ~/.local/share/chezmoi/.chezmoitemplates/nvim/init.lua
# or, for VS Code:
cp ~/AppData/Roaming/Code/User/settings.json ~/.local/share/chezmoi/.chezmoitemplates/vscode-settings.json
```
then `chezmoi diff` (should come back empty) to confirm. That wholesale copy can introduce a
harmless line-ending-only diff (live files are CRLF, the template store normalizes to LF) — if
`chezmoi apply` prompts about it afterward, it's the same non-issue seen with `lazy-lock.json`
during the original migration, safe to overwrite. To avoid that churn entirely, use
`chezmoi diff -- <path>` first to see exactly what you changed, and hand-apply just that edit
to the template instead of copying the whole file.

**Either way, chezmoi doesn't touch git.** Once the source state has what you want (via `add`,
`apply`, or a direct edit):
```bash
chezmoi cd
git add -A && git commit -m "..." && git push
```
Nothing reaches GitHub until that push happens.

## What's tracked here

- `dot_bashrc`, `dot_bash_profile` — Git Bash shell config (fully portable, no OS branching needed)
- `dot_gitconfig.tmpl` — global git identity (name/email) and diff tool settings. The nvim
  path for `nvimdiff` is set on Windows only
- `dot_ssh/config` — SSH host aliases/settings only, never keys (started empty — see `CONFIGURATION.md`)
- `dot_ssh/encrypted_id_ed25519_debugpc.age` + `dot_ssh/id_ed25519_debugpc.pub` — the SSH key
  pair for `debugpc`. The private key is age-encrypted; see "Encrypted files" below
- `dot_ssh/encrypted_id_ed25519_github.age` + `dot_ssh/id_ed25519_github.pub` — the SSH key
  pair for GitHub, encrypted the same way
- `.chezmoi.toml.tmpl` — generates chezmoi's own config (`~/.config/chezmoi/chezmoi.toml`) on
  `chezmoi init`, and stops with instructions if the age key file is missing
- `dot_minttyrc` — mintty font config. Windows/Git-Bash-only; excluded on Linux via `.chezmoiignore`
- `dot_vscode/extensions.txt` — list of installed VS Code extension IDs (portable, no branching)
- `winget-packages.json` — list of winget-installed software (like `pip freeze`, but for
  winget). Windows-only concept; excluded on Linux via `.chezmoiignore`
- `.chezmoitemplates/vscode-settings.json` + its two `.tmpl` wrappers — VS Code user settings
- `dot_claude/settings.json` — Claude Code global settings. `~/.claude/` is the same path on
  every OS, so no templating needed —
  see `CONFIGURATION.md` for what's deliberately excluded from `~/.claude/` (credentials,
  session history, caches, org-managed policy)
- `.chezmoitemplates/nvim/` (18 files) + its 36 `.tmpl` wrappers — Neovim config, built
  mainly to back the `asvetliakov/vscode-neovim` VS Code extension. Standalone Neovim is also
  the git diff tool

## What's deliberately NOT tracked

- **Other SSH keys** (`~/.ssh/`) — only the `debugpc` and GitHub keys are tracked
  (encrypted). Any other key is a secret: add it with `chezmoi add --encrypt`, or copy it to
  a new machine yourself over a secure channel.
- **Neovim plugin data** (`nvim-data`) — this is just downloaded plugin code. It's rebuilt
  automatically from `lazy-lock.json` via a `run_onchange_after_` script (see below), so
  committing it would be dead weight.
- **VS Code caches/session data** (`globalStorage`, `History`, `workspaceStorage`, etc.) —
  internal state, not real config.

## Setting up on a brand new machine

**1. Install chezmoi:**
- Windows: `winget install twpayne.chezmoi`
- Linux: see [chezmoi's install page](https://www.chezmoi.io/install/) for your distro's
  package manager, or the one-line installer script.

**2. Restore the age key file from Proton Pass** — only on a machine that should hold your
SSH private keys. Skip this step on a machine that should not (e.g. `debugpc`, a shared or
test machine), and answer **no** to the question in step 3. Open the Proton Pass entry
**`decrypt_ssh_config_key`** and save its contents (three lines, the last starts
`AGE-SECRET-KEY-`) to:
- Windows: `C:\Users\<you>\.config\chezmoi\key.txt`
- Linux: `~/.config/chezmoi/key.txt`

chezmoi needs this file to decrypt the `debugpc` and GitHub SSH private keys. If you answer
yes in step 3 and the file is absent, step 3 stops with a "Missing age key file" message.
See "Encrypted files" below.

**3. Initialize and apply in one step:**
```bash
chezmoi init --apply --less-interactive --keep-going https://github.com/padraig-linea/dotfiles.git
```
This clones over HTTPS, so it needs no SSH key. Git asks you to sign in to GitHub. (Do not
use the SSH form `git@github.com:...` here: the GitHub SSH key only arrives once this step
has run.)

It asks one question, once per machine:
```
Restore SSH private keys on this machine (needs the age key file from Proton Pass)?
```
- **yes** — restores the `debugpc` and GitHub key pairs. Needs `key.txt` from step 2.
- **no** — skips every `~/.ssh/id_*` file. `key.txt` is not needed. Everything else in this
  repo, including `~/.ssh/config`, is applied as normal. Then skip step 3a.

`--keep-going` makes chezmoi continue past a file or script that fails, then list the errors
at the end. Without it, the first error stops everything after it. **Expect two errors on a
new machine:** the nvim-plugin and VS Code-extension scripts report `SKIPPED ... not
installed`, because `nvim` and `code` only arrive in step 5. That is normal; step 6 runs them
again.

**3a. Load the `debugpc` key into the Windows SSH agent** (Windows only, once per machine).
In an **administrator** PowerShell, enable the agent service, which is disabled by default:
```powershell
Set-Service ssh-agent -StartupType Automatic; Start-Service ssh-agent
```
Then, in a normal terminal:
```powershell
ssh-add $HOME\.ssh\id_ed25519_debugpc
```
It asks for the key's passphrase once (also stored in Proton Pass). The agent keeps the key
across reboots. After that, `ssh debugpc` and VS Code Remote-SSH connect without a prompt.

**Always use `--less-interactive` (or `--interactive`) on a new machine, never bare
`chezmoi apply` or `--force`.** By default, `chezmoi apply` only prompts about files it
previously wrote and that changed since — for files that already exist but were never
chezmoi-managed before (exactly the new-machine case), plain `apply` silently overwrites them.
`--less-interactive` prompts before touching those too. If you want to review everything
first without changing anything, run `chezmoi diff` before `apply`.

**4. Open a new terminal window** so the new `.bashrc` (with its eza/tree aliases) and the
`chezmoi` binary's `PATH` entry both take effect.

**On Windows specifically**, step 3's apply will try to run the `.ps1` restore scripts (nvim
plugins, VS Code extensions) and may fail with `running scripts is disabled on this system` —
PowerShell's default execution policy blocks unsigned local scripts. Fix with (adjust scope to
taste; `CurrentUser` doesn't need admin):
```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```
then re-run `chezmoi apply --less-interactive --keep-going`.

**5. Install the software** (Windows): see the winget command under "This repo is config only"
below. Then open a new terminal so `nvim` and `code` are on `PATH`.

**6. Run apply once more:**
```bash
chezmoi apply --less-interactive --keep-going
```
This runs the scripts that step 3 skipped (nvim plugins, VS Code extensions). It should end
with no errors. `chezmoi status` then prints nothing.

### What happens when something fails

- **A script that fails is retried on the next `chezmoi apply`.** chezmoi only records a script
  as done when it exits 0. The restore scripts exit 1 when their tool is missing or a step
  fails, so nothing is skipped for good.
- **One bad VS Code extension does not block the others.** The script installs the rest, then
  lists the failures and exits 1. If an extension no longer exists, remove its line from
  `~/.vscode/extensions.txt` and run `chezmoi re-add`.
- **One unavailable winget package does not block the others**, because of
  `--ignore-unavailable`.
- **The font download can fail** with no network or behind a proxy. The other scripts still run
  under `--keep-going`, and the next apply retries the font.
- **Re-running apply is always safe.** It only changes what still differs from the repo.

## Encrypted files

chezmoi encrypts individual files with [age](https://age-encryption.org/) (built into
chezmoi, nothing extra to install). Only files added with `chezmoi add --encrypt` are
encrypted; everything else in this repo is plain text. Currently that is two files:
- `dot_ssh/encrypted_id_ed25519_debugpc.age` → `~/.ssh/id_ed25519_debugpc`
- `dot_ssh/encrypted_id_ed25519_github.age` → `~/.ssh/id_ed25519_github`


- **The age key file** is `~/.config/chezmoi/key.txt`. It decrypts every encrypted file here.
  It is **never committed**. Its only backup is the Proton Pass entry
  **`decrypt_ssh_config_key`**. If both copies are lost, the encrypted files cannot be
  recovered: generate new SSH keys and add their public halves to `debugpc` and GitHub again.
- **The `debugpc` key keeps its own passphrase** as a second layer. `chezmoi apply` restores
  the key file; `ssh-add` (step 3a above) asks for the passphrase.
- **The GitHub key has no passphrase** (as of 2026-12-14), so age is its only protection in
  this repo. Anyone holding `key.txt` and a copy of the repo can use it.
- **Machines without the keys.** A machine that answered no at `chezmoi init` ignores every
  `~/.ssh/id_*` file (private and `.pub`), via `.chezmoiignore`. chezmoi never decrypts them
  there and reports no drift for them. Such a machine can hold its own key under the same
  name, e.g. a GitHub key generated locally as `~/.ssh/id_ed25519_github`; the shared
  `~/.ssh/config` already points at that name. This controls which files are written, not
  access: the encrypted keys are still in the repo clone, and `key.txt` would decrypt them.
  See "GitHub over SSH on a machine without the keys" below for the setup.
- **To change the answer later:** edit `restoreSshKeys` in `~/.config/chezmoi/chezmoi.toml`,
  or delete that file and run `chezmoi init` again. Changing yes to no stops chezmoi managing
  the key files; it does not delete them.
- **To encrypt another secret:** `chezmoi add --encrypt ~/<path>`, then commit and push. An
  SSH key named `id_*` is covered by the same question automatically.
- **The Windows SSH agent's copy of a key does not move between machines.** It is stored in
  the registry, tied to the Windows account. The key file is what gets backed up.

### GitHub over SSH on a machine without the keys

The shared `~/.ssh/config` tells ssh to use **only** `~/.ssh/id_ed25519_github` for
`github.com` (`IdentitiesOnly yes`). A machine that answered no has no such file, so
`ssh -T git@github.com` fails with:
```
no such identity: ...\.ssh/id_ed25519_github: No such file or directory
git@github.com: Permission denied (publickey).
```
Give that machine its own key under that name. Do not edit `~/.ssh/config` there: chezmoi
manages it on every machine, so the edit shows as drift and the next apply reverts it.

- **If the machine already has a GitHub key under another name** (e.g. `id_ed25519`), copy it:
  ```powershell
  Copy-Item $HOME\.ssh\id_ed25519     $HOME\.ssh\id_ed25519_github
  Copy-Item $HOME\.ssh\id_ed25519.pub $HOME\.ssh\id_ed25519_github.pub
  ```
- **Otherwise generate one** and add the `.pub` contents to your GitHub account (Settings →
  SSH and GPG keys):
  ```powershell
  ssh-keygen -t ed25519 -f $HOME\.ssh\id_ed25519_github
  ```

**If ssh then reports `Load key "...": bad permissions`** (Windows only): Windows OpenSSH
refuses a private key that any other account can read. Git Bash uses Windows OpenSSH (see
`.bashrc`), so this applies there too. It happens when another account has access to the
profile folder, as on `debugpc`. Restrict the key to its owner:
```powershell
icacls $HOME\.ssh\id_ed25519_github /inheritance:r /grant:r "$env:COMPUTERNAME\${env:USERNAME}:(F)" "NT AUTHORITY\SYSTEM:(F)" "BUILTIN\Administrators:(F)"
```
For a domain or Entra ID account, replace `$env:COMPUTERNAME` with `$env:USERDOMAIN`. Check
with `ssh -T git@github.com`; it should answer `Hi <user>! You've successfully authenticated`.

## This repo is config only — software still needs installing separately

Cloning/applying this repo brings back your *settings*, not the *programs* themselves:

- **Neovim plugins** are restored automatically — a `run_onchange_after_` script (OS-gated,
  `.sh.tmpl`/`.ps1.tmpl` pair) runs `nvim --headless "+Lazy! restore" +qa` on apply, and
  re-runs automatically whenever `lazy-lock.json`'s content changes.
- **VS Code extensions** are restored automatically the same way, from `dot_vscode/extensions.txt`.
- **winget packages** (Windows only) — reinstall manually:
  `winget import -i winget-packages.json --ignore-unavailable` (add `--ignore-version-numbers`
  to grab latest versions instead of the exact ones recorded). Regenerate this file after
  installing something new: `winget export -o winget-packages.json --accept-source-agreements`.
  Left manual deliberately — it installs ~38 arbitrary packages (some large/interactive, e.g.
  Office, Teams), not appropriate for an unattended background script.
- **CaskaydiaCove Nerd Font** — installed automatically by the `run_once_after_install-nerd-font`
  script (Windows only). Windows Terminal's `settings.json` is tracked as a whole file, so its
  profiles (fonts included) are deployed directly by `chezmoi apply`. See `CONFIGURATION.md`
  for a manual fallback procedure for the font and a full inventory of everything this repo
  tracks or automates.
