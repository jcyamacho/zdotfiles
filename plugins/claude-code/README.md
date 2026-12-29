# claude-code

Manages Claude Code through its native installer and Claude Desktop through
its Homebrew cask.

## Claude Code

- `install-claude-code` installs Claude Code in `~/.local/bin`.
- `cc [args...]` runs `claude`. If the display flickers, run `/tui fullscreen`
  once in a session. Claude Code saves that choice for later sessions.
- `cc-full [args...]` runs `cc` without `DO_NOT_TRACK`. When that variable is
  set, Claude Code
  [turns off some features](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching),
  such as `/skill-doctor` and `/ship`. In a `cc-full` session, Claude Code sends
  telemetry, and the commands that it runs do not see `DO_NOT_TRACK` either.
- `claude-code-config` opens `~/.claude` in `$EDITOR`. `cc-config` is an alias.
- `claude-code-settings-save-to-gist` and `claude-code-settings-load-from-gist`
  save `~/.claude/settings.json` to, or restore it from, your secret gist
  described as `claude-code-settings`. They call the GitHub API through `gh`,
  so sign in first with `gh auth login`. Anyone with a secret gist's URL can
  read it, so keep credentials out of that file.
- `claude-skill-usage [days]` lists the skills you used in the last `days`
  days (30 by default), most used first, with the use count and the date of
  the last use. The count covers all uses, not only those days, because Claude
  Code does not store the date of each use.
- `claude-commit` commits the staged changes with a message that Claude Code
  writes. `cc-commit` is an alias. See [Commit Messages](#commit-messages).
- `update-claude-code` updates the CLI and reloads the shell.
- `update-claude-code-marketplaces` refreshes all configured marketplaces.
- `uninstall-claude-code` removes the CLI and asks whether to delete its data.
  Claude Desktop also uses that data.

`update-all` updates both the CLI and its marketplaces.

### Commit Messages

`claude-commit` runs `claude -p` with the `haiku` model, thinking off, no
tools, and no saved session. `--safe-mode` skips your CLAUDE.md, hooks,
plugins, and MCP servers. The command:

1. Stops with an error when nothing is staged.
2. Sends Claude the staged diffstat, the staged diff, and the subjects of the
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

## Claude Desktop

- `install-claude-desktop` installs or adopts the Claude Homebrew cask.
- `claude-desktop-config` opens `claude_desktop_config.json` in `$EDITOR`.
- `claude-desktop-open [dir]` opens a new Claude Desktop session in `dir`, or
  in the current directory. `cc-desktop` is an alias.
- `uninstall-claude-desktop` asks whether to delete app data, then removes the
  cask, downloaded builds, and caches.
