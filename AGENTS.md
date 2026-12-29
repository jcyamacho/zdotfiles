# AGENTS.md

This repository installs, configures, updates, and uninstalls the tools that its
users need day to day. When a tool is installed, its plugin gives it an
opinionated setup: shell init, defaults, aliases, helper functions, and
sometimes a bundled config. Keep the code as simple as possible and the shell
startup fast and secure.

Several people share this setup across different Macs, and each Mac has its own
set of installed tools. Every change must work for all of them, whatever the
current machine has installed.

Support only Macs with Apple silicon. Do not add code for Intel Macs, such as
the `/usr/local` Homebrew prefix, and do not reject a package because it has no
Intel build.

## When a change is worth making

- Make a change only when it fixes a real bug, or when its benefit is decisive
  and clearly outweighs the code, dependencies, and maintenance that it adds.
  Simpler code and a measured gain in startup or prompt time are benefits. Skip
  marginal improvements, consistency-only edits, and defensive extras.
- A change can replace how something works, as long as users can still do what
  they could do before. Do not remove a plugin because its tool is not installed
  on the current machine or overlaps with another tool.
- Let the tool, its installer, or Homebrew do what it already does instead of
  repeating it here. When a fix would add code only to preserve an override of
  an installer's default, propose removing the override first. The opinionated
  setup of a tool is not such an override: keep it unless it stops being useful.
- For a self-managed tool, use the installer's own uninstall action when it has
  one. When the installer puts a standalone binary into a directory that you can
  choose, always pass `$LOCAL_BIN_DIR`, which is always `~/.local/bin`, even when
  it is the installer's default. Let the installer choose where anything else
  goes, such as an app. When a tool keeps everything in its own directory, such
  as `~/.<tool>`, keep that directory and prepend its `bin` to `$path`.

## Startup

`zshrc.sh` sources the root-level `_*.zsh` files, runs `compinit`, and then has
Antidote source the plugins that `.zsh_plugins.txt` lists.

- Put code in a root-level `_<name>.zsh` file only when it is not optional or
  must run before Antidote, for example to reach `$fpath` before `compinit`.
  Anything that depends on an optional binary belongs in `plugins/`.
- Bootstrap only Antidote, Homebrew, and Starship at startup. Everything else
  installs through `install-<tool>`.

### Plugin list

- Edit `.zsh_plugins.txt`, never the generated `.zsh_plugins.zsh`. The shell
  regenerates it when the list is newer.
- Keep this load order:
  1. Tool, completion, history, and keybinding plugins.
  2. Dev-tool managers such as mise, because their activation must override the
     shims and paths of other plugins.
  3. UX plugins (autosuggestions, syntax highlighting, you-should-use), so their
     ZLE hooks wrap the final widgets.
- To load a remote plugin only when a condition holds, use
  `conditional:"<expr>"`, for example `conditional:"exists fzf"`.
- Never use `kind:defer`. Deferred plugins block input after the prompt
  appears, so the shell feels frozen.

### Completions

- A plugin runs after `compinit`, so its `$fpath` additions are too late. Call
  `compdef` or use `cache-completion` in a plugin, and put anything else that
  `compinit` must see in a root-level `_<name>.zsh`.
- `zshrc.sh` rebuilds the completion dump only when a directory on `$fpath` is
  newer than the dump. Never call `compinit -C` without that check, and add,
  rename, or delete a file in those directories only when a completion changes.
- A completion generated for the first time appears in the next shell or after
  `reload`. Do not work around it.

## Helpers

Use these functions from `_utils.zsh` instead of writing new code:

- `exists <cmd>`: checks `$path` for an executable. Use it instead of
  `$commands[cmd]`, which rehashes every `$path` directory after a path change.
- `source-cached-output [--dep <file>]... <cmd> <args...>`: caches a tool's zsh
  init and sources it. The cache follows changes to the binary and to the
  calling plugin file. Pass `--dep <file>` for any other file that the output is
  built from, such as the tool's config. Do not use it for output that depends
  on the session, such as the current `PATH`.
- `cache-completion <cmd> <args...>`: caches a tool's `#compdef` completion on
  `$fpath`. Two cases need something else:
  - When the tool's Homebrew package installs the completion into
    `site-functions`, cache nothing.
  - When the script only defines its function and calls `compdef`, the first Tab
    would complete nothing, so use `source-cached-output`.
- `_run_remote_installer <url> [--env K=V]... [-- args...]`: downloads an
  installer over HTTPS and runs it with `~/.zshrc` locked.
- `_run_with_zshrc_locked <cmd> [args...]`: makes `~/.zshrc` read-only while the
  command runs. Use it for an updater that is known to write to that file.
- `confirm <prompt> [yes|no]`: use it for every destructive yes/no prompt. When
  the prompt guards the whole command, write
  `confirm "..." no || { info "Aborted"; return 0; }`.
- `edit` and `edit-wait`: open a file in `$EDITOR`. Use `edit-wait` only when
  the next step needs the saved file.
- `info`, `warn`, and `error`: colored output. `error` writes to stderr.
- `run-quiet <cmd> [args...]`: shows a command's output only when it fails.
- `reload`: replaces the interactive shell, so code after it never runs and only
  exported variables survive. End lifecycle functions with it. To call several
  lifecycle functions, run the loop in an anonymous function that sets
  `local _zdotfiles_reload_deferred=1`, then report failures and call `reload`
  once after it. Do not `unset` that variable, because an unset local hides a
  caller's deferral.

## Shell rules

- Prefix external commands with `command` and builtins with `builtin` to bypass
  aliases, and pass `--` before path operands, as in `command rm -f -- "$path"`.
  Exception: macOS `chmod` rejects `--`.
- Use `builtin print -r --` instead of `echo`, and `${1:?message}` for required
  arguments.
- Prefer zsh expansion over subshells and pipes for simple transforms.
- Separate a `local` declaration from its assignment when the command's exit
  status matters.
- Target macOS 15 or later. Use the utilities that it ships, such as `jq`,
  `curl`, and `trash`, without an `exists` guard or an install step, and avoid
  GNU-only options. Before you use a system utility that is new to this
  repository, confirm that macOS 15 ships it, because the current machine may be
  newer. If you cannot confirm it, guard it with `exists`. Do not depend on the
  bundled `perl` or `ruby`, which Apple has deprecated.
- Never use `sudo`, interactive installers, or `curl | sh`. The only exception
  is the existing Homebrew bootstrap.
- Never `eval` untrusted input, and never log or cache secrets. Create temp
  files with `mktemp`.
- Never pass untrusted text, such as file names, to prompt expansion like
  `print -P`. Starship sets `promptsubst`, so `$(...)` in that text runs.
  Print it with `builtin print -r --` and color it with `$fg`.

### Variables and paths

- Prepend directories with `path=("$NEW_DIR" "${path[@]}")`, or append them when
  they must not outrank existing entries. Do not redeclare `path`: `zshrc.sh`
  already makes it unique.
- Use `export` only for variables that external processes read, and a plain
  global for configuration that only the shell reads.
- For a variable needed only while a file loads, use `typeset _name="value"` and
  `unset _name` after the last use. Use `typeset -g` only for private state that
  plugin functions need later.
- Before you remove or rename an exported variable, check the tool's official
  documentation or source and find out why it was added. A missing local
  reference does not prove that child processes ignore it.
- Disable a tool's telemetry when the opt-out disables nothing else, such as
  feature flags. The global `DO_NOT_TRACK` is a deliberate exception: keep it
  exported, although it also turns off some Claude Code features. Users who want
  those features start Claude Code through an alias that unsets it.

## Plugins

### Ownership and guards

Choose who owns the tool first. The guard decides whether a plugin defines the
tool's configuration and `uninstall-<tool>`, or only `install-<tool>`:

| Owner | Use when | Guard |
| --- | --- | --- |
| Homebrew formula | It has no heavy dependencies (check `brew info`) | `exists <cmd>` |
| Homebrew cask | Same as a formula | `[[ -d "$HOMEBREW_PREFIX/Caskroom/<cask>" ]]` |
| The tool's installer (self-managed) | Homebrew would add runtimes such as node or python | The installed path, such as `[[ -x "$LOCAL_BIN_DIR/<cmd>" ]]` |

- For casks and self-managed tools, do not guard on `exists`: a copy installed
  another way must get `install-<tool>`, not lifecycle commands that act on it.
- For a formula whose command macOS also ships, guard on
  `[[ -x "$HOMEBREW_PREFIX/bin/<cmd>" ]]`, because `exists` is always true.
- When the source leaves no file to test for, such as npm global packages, guard
  on `exists <cmd>`.
- `exists` does not prove who owns the tool. When a formula's uninstaller
  deletes data or runs other steps before `brew uninstall`, make it stop first
  unless `brew list --formula <formula>` succeeds. For npm and similar sources,
  make the uninstaller stop unless that source owns the tool.
- Never guard on `exists brew`, because Homebrew is always present. Guard
  lifecycle functions that need an optional package manager such as `npm`, and
  use an early `exists npm || return` only when the whole file depends on it.

### Lifecycle

- Install and upgrade with `--no-ask` in scripted `brew` calls. Do not export
  `HOMEBREW_NO_ASK`, so manual commands keep Homebrew's confirmation.
- Install casks with `--adopt`, so an app installed outside Homebrew is taken
  over, and uninstall them with `--force`, so a half-installed cask is removed.
  Never pass `--force` to uninstall a formula: it deletes every installed
  version.
- Stop before `reload` when the main operation, or a step that later steps need,
  fails: `command ... || return`. Other cleanup and optional configuration are
  best-effort.
- Copy bundled config on install only when the user has none. Explicit
  `*-restore-config` and copy commands overwrite it.
- In an uninstaller, remove without asking the tool and everything that a
  reinstall can recover, such as caches, runtimes, toolchains, and global
  packages. Files in `$ZDOTFILES_CACHE_DIR` can stay.
- Ask before deleting data that a reinstall cannot recover, such as history,
  sessions, credentials, config directories, and workspaces. Use
  `if confirm "Delete ... in <path>?" no; then ... fi`, so declining keeps the
  data and the uninstall continues. When the tool can only delete both kinds
  together, the prompt guards that deletion.
- Add an updater for every self-managed tool. For Homebrew tools, add one only
  when they need steps after the upgrade, because `update-brew` does the rest.
- Write an updater as `_update_<tool>`, registered in `updates`, plus a public
  `update-<tool>` that adds `reload`. When the update never needs `reload`, such
  as for models or data, register one public function directly.
- Plugins that manage no binary, such as aliases or helper functions, need no
  lifecycle functions.

### Canonical templates

Replace the placeholders and add only the configuration that the tool requires.

Brew-managed (for a cask, guard on
`[[ -d "$HOMEBREW_PREFIX/Caskroom/tool" ]]`, install with
`--cask --adopt`, and uninstall with `--cask --force`):

```zsh
if exists tool; then
  # Tool configuration, aliases, and functions.

  uninstall-tool() {
    info "Uninstalling tool..."
    command brew uninstall tool || return
    reload
  }
else
  install-tool() {
    info "Installing tool..."
    command brew install --no-ask tool || return
    reload
  }
fi
```

Self-managed (remove `source-cached-output` when the tool has no shell init):

```zsh
if [[ -x "$LOCAL_BIN_DIR/tool" ]]; then
  source-cached-output tool init zsh

  uninstall-tool() {
    info "Uninstalling tool..."
    command rm -f -- "$LOCAL_BIN_DIR/tool" || return
    reload
  }

  _update_tool() {
    info "Updating tool..."
    command tool self-update
  }

  update-tool() {
    _update_tool || return
    reload
  }

  updates+=(_update_tool)
else
  install-tool() {
    info "Installing tool..."
    _run_remote_installer "https://..." \
      -- --bin-dir "$LOCAL_BIN_DIR" || return
    reload
  }
fi
```

### Files and documentation

- Use a single file, `plugins/<tool>.zsh`, by default. Use `plugins/<tool>/`
  with `<tool>.plugin.zsh` and a `README.md` when the plugin ships config files
  or needs detailed documentation.
- Start plugin files with `# <tool> (<short description>): https://...`. Omit
  the URL when the plugin wraps no external tool.
- Add each new plugin to `.zsh_plugins.txt` and to the root `README.md`, where
  plugins that install nothing go in the Utility Plugins section.
- A plugin's `README.md` documents only that plugin and does not link to other
  README files in this repository. When several plugins share a behavior,
  document it in each one's README.

## Validation

- Run `zsh -n <file>` on every edited shell file.
- After changing `zshrc.sh`, a root-level `_*.zsh`, `.zsh_plugins.txt`, or
  code that runs while a plugin loads, run `zsh -lic exit` twice. The first run
  can print progress while it rebuilds caches. The second must print nothing.
  Set `TERM=xterm-256color` when the environment has no terminal type, because
  plugins that call `tput` print errors without it.
- When a change can affect startup time, compare before and after with
  `zsh -ic zsh-startup-bench` (10 timed runs) and find the cause with
  `zsh -ic zsh-startup-profile` (zprof).
- CI runs the syntax check and a startup in an empty home directory on macOS 15.
  Read `.github/workflows/ci.yml` when a run fails or a change needs a new
  check there.
