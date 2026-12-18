# AGENTS.md

Prioritize a secure, fast shell startup and minimal diffs.

## Architecture

`zshrc.sh` is sourced by `~/.zshrc` and loads, in order:

1. The cache directory, the completions directory on `$fpath`, and
   `$CUSTOM_TOOLS_DIR` on `$path`
2. `_utils.zsh`: shared helpers
3. The `updates` array and `update-all`
4. `_brew.zsh`: Homebrew discovery, bootstrap install, `site-functions` on
   `$fpath`, and updater
5. `_starship.zsh`: prompt bootstrap, configuration, and updater
6. History size and options
7. `compinit` and the completion matching style
8. Antidote: builds `.zsh_plugins.zsh` from `.zsh_plugins.txt` and sources it

Put code in a root-level `_<name>.zsh` file only when it is not optional or
must run before Antidote, for example to reach `$fpath` before `compinit`.
Anything that depends on an optional binary belongs in `plugins/`.

Bootstrap only Antidote, Homebrew, and Starship at startup. Everything else
installs through `install-<tool>`.

### Plugin list

- Edit `.zsh_plugins.txt`, never the generated `.zsh_plugins.zsh`. The shell
  regenerates it when the list is newer.
- Keep this load order:
  1. Tool, completion, history, and keybinding plugins load before UX plugins,
     so later ZLE hooks wrap the final widget state.
  2. Dev-tool managers such as mise load after tool plugins, because their
     activation overrides other plugins' shims and paths.
  3. UX plugins (autosuggestions, syntax highlighting, you-should-use) load
     last.
- To load a remote plugin only when a condition holds, use
  `conditional:"<expr>"`, for example `conditional:"exists fzf"`. Antidote
  pastes the expression verbatim as an `if` condition.
- Never use `kind:defer`. Deferred plugins block input after the prompt
  appears, so the shell feels frozen
  (see <https://github.com/romkatv/zsh-defer/issues/13>).

### Completions

`zshrc.sh` runs `compinit` before Antidote sources the plugins, so:

- A plugin's `$fpath` addition is too late for `compinit`. Put anything
  `compinit` must see in a root-level `_<name>.zsh`.
- Plugins can call `compdef` to register dynamic completion functions.
- `zshrc.sh` rebuilds the completion dump only when a directory on `$fpath`
  is newer than the dump, which is how the next shell picks up completions
  that `cache-completion` wrote during plugin load. Otherwise it loads the
  dump with `compinit -C`, which skips the `$fpath` scan and the security
  audit. Never call `compinit -C` without that check before it.
- Add, rename, or delete a file in a `$fpath` directory only when a completion
  changes, because each such change rebuilds the dump in the next shell.
- A completion generated for the first time appears in the next shell or
  `reload`, because `compinit` already ran when the plugin wrote it. Do not
  work around it.

### Key helpers (`_utils.zsh`)

- `exists <cmd>`: checks `$path` for an executable, ignoring aliases and
  functions. Use it instead of `$commands[cmd]`, which rehashes every `$path`
  directory after a path change.
- `source-cached-output [--dep <file>]... <cmd> <args...>`: caches a
  command's zsh output and sources it. It regenerates the cache when the binary
  or the calling plugin file is newer, so argument changes apply on the next
  load. When the output is also built from a file, such as the tool's config,
  pass it with `--dep <file>` so edits to it regenerate the cache. Use it only
  for output that is identical in every session; for example,
  `mise activate zsh` includes the current `PATH`, so it is not cached. For
  `#compdef` output, use `cache-completion`.
- `cache-completion <cmd> <args...>`: writes a tool's `#compdef` completion to
  `$ZDOTFILES_CACHE_DIR/completions/_<cmd>`, a directory already on `$fpath`.
  It regenerates like `source-cached-output`. If the script only defines its
  function and calls `compdef` when autoloaded, the first Tab completes
  nothing; source it with `source-cached-output` instead. If the tool's Homebrew
  package already installs the completion into `site-functions`, cache
  nothing.
- `_run_remote_installer <url> [--env K=V]... [-- args...]`: downloads the
  script over HTTPS to a temp file and runs it with the interpreter its
  shebang names, while `~/.zshrc` is locked.
- `_run_with_zshrc_locked <cmd> [args...]`: locks `~/.zshrc` while an updater
  known to write it runs, then unlocks it, even when the command fails.
- `confirm <prompt> [yes|no]`: terminal-only yes/no prompt. It accepts `y`,
  `yes`, `n`, `no`, or Enter for the default, and re-prompts on invalid input.
- `edit` and `edit-wait`: open a file in `$EDITOR`. `edit` drops a `--wait`
  flag so GUI editors return at once; other editors still wait. Use
  `edit-wait` only when the next step needs the saved file, such as a
  `reload`.
- `info`, `warn`, `error`: colored output. `error` writes to stderr.
- `run-quiet <cmd> [args...]`: runs a command or function and shows its output
  only when it fails.
- `reload`: replaces the interactive shell with a new one, so only exported
  variables carry over and code after it never runs. Lifecycle functions end
  with it. It does nothing in scripts, `zsh -c`, and subshells, and returns 1
  while jobs are running or stopped. A function that calls several
  lifecycle functions runs its loop in an anonymous function that sets
  `local _zdotfiles_reload_deferred=1`, then reports failures and calls
  `reload` once. Do not `unset` the variable instead, because an unset local
  hides a caller's deferral.

## Core rules

- Follow `.editorconfig` and keep single blank lines.
- Keep implementations minimal. Make a change only when it fixes a real bug,
  or when its benefit is decisive and clearly outweighs its size and
  complexity. Skip marginal improvements, consistency-only edits, and
  defensive extras.
- Start plugin files with `# <tool> (<short description>): https://...`. Omit
  the URL when the plugin wraps no external tool.
- Quote scalars (`"$var"`) and pass arrays as `"${array[@]}"`.
- Use `[[ ... ]]`, `local`, `${1:?message}`, and
  `while IFS= read -r line`.
- Give variables the smallest useful scope. Separate declaration from
  assignment when the command's exit status matters.
- Use `builtin print -r --` instead of `echo`. Prefix external commands with
  `command` and builtins with `builtin` to bypass aliases, and pass `--` before
  path operands, as in `command rm -f -- "$path"`. Exception: macOS `chmod`
  rejects `--` and treats it as a file name.
- Prefer zsh expansion over subshells and pipes for simple transforms.
- Target macOS 15 or later. Use the utilities it ships in `/usr/bin`, `/bin`,
  `/usr/sbin`, and `/sbin`, such as `jq`, `plutil`, `curl`, `security`, and
  `trash`, without an `exists` guard or an install step. They are the BSD
  variants, so avoid GNU-only options. A utility on the current machine may
  be newer than macOS 15: before using one that this repository does not use
  yet, confirm that macOS 15 ships it, from the HISTORY section of its man
  page or an external source, and guard it with `exists` when you cannot. Do
  not add code that depends on the bundled `perl` or `ruby`, which Apple has
  deprecated.
- Use `confirm` for destructive yes/no prompts instead of custom `read` logic.
  When the prompt guards the whole command, abort on decline with
  `confirm "..." no || { info "Aborted"; return 0; }`.
- Never use `sudo`, interactive installers, or `curl | sh`. The one exception
  is the Homebrew bootstrap: Homebrew's official installer is interactive and
  may ask for `sudo`, and nothing else can install it.
- Never `eval` untrusted input. Use `source-cached-output` for tool init.
- Use `mktemp` for temp files, and never log or cache secrets.
- Never pass untrusted text, such as file names, to prompt expansion like
  `print -P`. Starship sets `promptsubst`, so `$(...)` in that text runs.
  Print it with `builtin print -r --` and color it with `$fg`.

## Plugin patterns

Choose the ownership model first:

| Pattern | Ownership | Use when |
| --- | --- | --- |
| Brew-managed | Homebrew owns install, removal, and updates | A formula or cask has no heavy dependencies (check `brew info`) |
| Self-managed | The tool's installer owns the binary and updates | Brew would pull extra runtimes such as node or python |

### Guards

- Guard a cask or a self-managed tool on the copy that its source installs
  instead of any copy on `$path`, so a copy installed another way gets
  `install-<tool>` instead of configuration and lifecycle commands that act on
  it. Check `[[ -d "$HOMEBREW_PREFIX/Caskroom/<cask>" ]]` for a cask, so
  `--adopt` can take over an app installed from the vendor's website, and the
  path where the installer puts the tool otherwise, such as
  `[[ -x "$CUSTOM_TOOLS_DIR/<cmd>" ]]`.
- Guard a formula on `exists <cmd>`. Homebrew's `bin` comes last on `$path`,
  so installing the formula would not replace a copy installed another way.
  When macOS ships a command with the same name, `exists` is always true, so
  guard on `[[ -x "$HOMEBREW_PREFIX/bin/<cmd>" ]]` instead.
  When an uninstaller deletes data or runs other steps before
  `brew uninstall`, make it stop first unless
  `brew list --formula <formula>` succeeds.
- When the source has no marker that a file test can check, such as npm global
  packages, guard on `exists <cmd>` and make the uninstaller stop unless the
  source owns the tool.
- Homebrew is a required bootstrap dependency, so never guard on
  `exists brew`.
- Guard lifecycle functions on optional package managers such as `npm`. Use an
  early `exists npm || return` only when the whole file depends on it.

### Lifecycle

- Add an updater only when the tool has an independent update path: always for
  self-managed tools, and for brew-managed tools only when they need extra
  post-update steps. `update-brew` updates the rest.
- Implement an updater as `_update_<tool>`, registered in `updates`, plus a
  public `update-<tool>` that runs `_update_<tool> || return` and then
  `reload`. When an update never needs `reload` (models, themes, data), define
  one public function and register it directly in `updates`.
- Propagate the failure of the primary operation before `reload`, and of any
  step that later steps depend on, with `command ... || return`.
- Keep secondary cleanup and optional configuration best-effort unless their
  success is part of the command's contract.
- Uninstallers always remove, without asking, the tool and everything a
  reinstall can recover: caches (for example `~/.cache/<tool>`), downloaded
  runtimes and toolchains, and global packages. They ask only before deleting
  data that cannot be recovered (history, sessions, credentials, API keys,
  config directories, workspaces such as `$GOPATH`), inside
  `if confirm "Delete ... in <path>?" no; then ... fi`, so declining keeps
  them. When the tool can only delete both kinds together, the prompt guards
  that deletion. Cached init and completion files in `$ZDOTFILES_CACHE_DIR`
  can stay; `zdotfiles-cache-clean` removes them.
- Installers copy bundled config only when the user has none, so a
  reinstall keeps the config an uninstall kept. Explicit `*-restore-config`
  and copy commands overwrite.
- Pass `--no-ask` to scripted `brew install` and `brew upgrade` calls. Do not
  export `HOMEBREW_NO_ASK`, so manual commands keep Homebrew's confirmation.
- Pass `--adopt` to scripted `brew install --cask` calls, so they take over an
  app or font installed outside Homebrew instead of failing.
- Pass `--force` to scripted `brew uninstall --cask` calls, so they also remove
  a cask that an interrupted Homebrew run left half installed or half removed,
  instead of failing. Do not pass it for formulae, where it means deleting
  every installed version.
- Utility-only plugins (aliases or helper functions, no managed binary) may
  omit lifecycle functions.

### Canonical templates

Use these templates for branch structure and lifecycle ownership. Replace the
placeholders and add only the configuration the tool requires.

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
if [[ -x "$CUSTOM_TOOLS_DIR/tool" ]]; then
  source-cached-output tool init zsh

  uninstall-tool() {
    info "Uninstalling tool..."
    command rm -f -- "$CUSTOM_TOOLS_DIR/tool" || return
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
      -- --bin-dir "$CUSTOM_TOOLS_DIR" || return
    reload
  }
fi
```

### Variables and paths

- Prepend directories with `path=("$NEW_DIR" "${path[@]}")`. `zshrc.sh`
  already declares `path` with `typeset -gU`, so do not redeclare it; `-U`
  keeps prepends deduplicated across reloads. Append instead when the
  directory must not outrank existing entries.
- Disable tool telemetry when the tool supports it and the opt-out disables
  nothing else, such as feature flags.
- For temporary variables used only while sourcing a file, use
  `typeset _name="value"` and `unset _name` after the last use.
- Use `typeset -g _name="value"` only when plugin functions need private state
  after the file is sourced. Reassigning it on `reload` is intentional.
- Use a plain global assignment for user configuration that the shell
  consumes, and `export` only for variables that external processes consume.
- Before removing or renaming an exported variable, check the tool's current
  contract in its official documentation or source, and find out why the
  variable was introduced. A missing local reference does not prove that
  child processes ignore it.
- Derive secondary paths from their owning base path at the point of use.

### File layout

- Use a single file, `plugins/<tool>.zsh`, by default.
- Use a subdirectory, `plugins/<tool>/` with `<tool>.plugin.zsh` and a
  `README.md`, when the plugin ships config files or needs detailed docs.
- A plugin's `README.md` documents only that plugin. Do not describe another
  plugin's commands or content, and do not link to other README files in this
  repository, including the root one.
  When several plugins expose the same behavior, document it in each one's
  README.

## Adding a plugin

1. Choose the ownership model and file layout.
2. Add the entry at the correct position in `.zsh_plugins.txt`.
3. Add the standard header, guards, and lifecycle functions.
4. Add an updater only where the lifecycle rules call for one.
5. List installable tools in the root `README.md`, and utility-only plugins in
   its Utility Plugins section.

## Validation

- Run `zsh -n <file>` on every edited shell file.
- After changing `zshrc.sh`, a root-level `_*.zsh`, `.zsh_plugins.txt`, or
  code that runs while a plugin loads, run `zsh -lic exit`. It must finish
  without errors or unexpected output.
- When a change can affect startup time, compare before and after with
  `zsh -ic zsh-startup-bench` (10 timed runs) and
  `zsh -ic zsh-startup-profile` (zprof).
- `.github/workflows/ci.yml` runs the syntax check and a startup in an empty
  home directory on each push to `main` and each pull request. Consult it when
  a CI run fails or when a change needs a new check there.

## References

Consult these style and security guides when a zsh question is not covered by
the rules above:

- <https://wiki.zshell.dev/community/zsh_handbook>
- <https://github.com/ohmyzsh/ohmyzsh/wiki/Secure-Code>
- <https://gist.github.com/ChristopherA/562c2e62d01cf60458c5fa87df046fbd>
