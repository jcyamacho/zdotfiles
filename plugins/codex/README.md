# codex

Manages the [OpenAI Codex CLI](https://developers.openai.com/codex/cli) and the
[ChatGPT](https://chatgpt.com/) desktop app, which includes Codex, through
their Homebrew casks, and adds `cdx` aliases and helpers for the Codex home
directory.

## Commands

| Command | Description |
| --- | --- |
| `cdx [args...]` | Alias for `codex` |
| `codex-config` | Open the `$CODEX_HOME` directory in `$EDITOR`. `cdx-config` is an alias |
| `codex-commit` | Commit the staged changes with a message from `codex exec`. `cdx-commit` is an alias. See [Generated Commit Messages](#generated-commit-messages) |
| `codex-clear-archived-sessions` | Delete the files and directories in `$CODEX_HOME/archived_sessions` without asking |
| `update-codex-marketplaces` | Refresh all configured Git marketplaces |
| `install-codex` | Install the `codex` cask |
| `uninstall-codex` | Uninstall the `codex` cask, then ask whether to delete `$CODEX_HOME` (default no) |
| `install-chatgpt` | Install the `chatgpt` cask |
| `uninstall-chatgpt` | Ask whether to delete the app's data and sign-in in `~/Library` (default no), uninstall the `chatgpt` cask, and delete its caches in `~/Library/Caches` |

## Environment Variables

| Variable | Default |
| --- | --- |
| `CODEX_HOME` | `~/.codex` |

The plugin reads `CODEX_HOME` but does not set it. To use another directory,
create it and export `CODEX_HOME` in `~/.zshrc`. Codex does not start when
`CODEX_HOME` points to a directory that does not exist.

Apps opened from the Dock or Finder do not inherit shell exports, so a custom
`CODEX_HOME` does not reach the ChatGPT desktop app opened that way.

## Generated Commit Messages

`codex-commit` runs `codex exec` with the `gpt-6-luna` model, low reasoning
effort, and a read-only sandbox. It saves no session and ignores
`$CODEX_HOME/config.toml` and the execpolicy rules, so your MCP servers and
hooks do not load. The command:

1. Stops with an error when nothing is staged.
2. Sends Codex the staged diffstat, the staged diff, and the subjects of the
   last 10 commits, so it can reuse their scopes. The diff leaves out `.env`
   and `.env.*` files, which may hold secrets, and lockfiles (`*.lock`,
   `*.lockb`, `package-lock.json`, `pnpm-lock.yaml`, `go.sum`), in any
   directory. Their names still appear in the diffstat.
3. Asks for a Conventional Commits 1.0.0 message with one of the types
   `feat`, `fix`, `refactor`, `docs`, `chore`, `test`, `ci`, or `build`, and a
   lowercase, imperative summary under 50 characters, not counting type and
   scope.
4. Commits right away with that message. To change it, run
   `git commit --amend`.

## Notes

- `install-codex` exists only while the `codex` cask is not installed, and the
  other Codex CLI commands exist only after it is. Likewise,
  `install-chatgpt` exists only while the `chatgpt` cask is not installed, and
  adopts an app installed from the website. `uninstall-chatgpt` exists only
  while the cask is installed.
- `update-brew` keeps the Codex CLI up to date, and the ChatGPT desktop app
  updates itself. `update-all` also runs `update-codex-marketplaces`.
- The ChatGPT desktop app reads its Codex config from `~/.codex` and bundles
  its own `codex`. `uninstall-chatgpt` keeps the data in `$CODEX_HOME`; the
  cask's zap removes `~/.codex` only when it is empty.
- The `codex` cask installs the zsh completion into Homebrew's
  `site-functions`. `cdx` uses the same completions as `codex`.
