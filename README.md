# 🏠 Dotfiles

Shell, git, editor and terminal configuration for macOS on Apple Silicon, plus
the Homebrew packages that go with it.

<img src="https://github.com/evertlammerts/dotfiles/blob/main/header.jpeg?raw=true" title="" alt="header" />

## Setup

Install the Xcode Command Line Tools (`xcode-select --install`), clone this
repository, then run the setup script with a profile:

```bash
git clone https://github.com/evertlammerts/dotfiles.git ~/projects/dotfiles
cd ~/projects/dotfiles
./setup.sh work        # shared tools and configuration, see Work machines below
./setup.sh personal    # also homelab hosts, huisarchief and personal packages
```

`./setup.sh <profile> links` only links the configuration and sets up commit
signing, without installing anything. Setup logs to `setup.log` next to the
script.

The full run:

- installs Homebrew and everything in `Brewfile` (and `personal/Brewfile`)
- installs the herdr integrations for Claude Code and Codex
- links GNU `timeout` from coreutils into `~/.local/bin`
- installs Python 3.12 and 3.13 with uv, pins 3.13 globally, and installs the
  uv tools pre-commit, git-filter-repo, just and py-spy
- installs Oh My Zsh and the Neovim plugins
- generates `~/.ssh/id_ed25519` and `~/.ssh/evert-signing` on the personal
  profile if they are missing, and adds the signing key to the allowed signers
  file
- sets Finder defaults, disables system sleep on the power adapter, and
  excludes `~/.cache` and `~/.ccache` from Time Machine

## Work machines: approval for every commit and push

On the work profile the GitHub key lives only in Bitwarden's SSH agent, which
asks before every signature and every SSH authentication. A coding agent can
then not sign a commit or push without a click. Before running
`./setup.sh work`:

1. Install the Xcode Command Line Tools: `xcode-select --install`.
2. In Bitwarden desktop, enable the SSH agent and set "Ask for authorization"
   to Always. "Remember until locked" lets any process sign until the vault
   locks.
3. Create an SSH key item in Bitwarden, save its public half as
   `~/.ssh/id_ed25519.pub`, and add it to GitHub twice: as an authentication
   key and as a signing key. Keep no private key in `~/.ssh/id_ed25519`;
   setup reports an error with one there.
4. Run setup from Terminal.app, then `gh auth login` with HTTPS, and answer
   no when it offers to authenticate Git with your GitHub credentials.

How it works:

- The work overlay points `SSH_AUTH_SOCK` at Bitwarden, and setup writes the
  signing key as a literal so git signs only through the agent.
- Git has no GitHub credentials for HTTPS. Clone public repos over HTTPS:
  fetching needs no prompt, and pushes are rewritten to SSH. Clone private
  repos over SSH, which prompts for fetches as well.
- The shared `ssh_config` turns off connection sharing for GitHub, so every
  push asks.

Expect one prompt per commit, per rebased or amended commit, and per push.
Git started from apps outside a shell cannot sign at all.

It stops the default paths, not a determined agent: committing with signing
disabled, pushing to a URL with a token in it, and writes through `gh` all
bypass it.

## Personal machines: approval for GitHub over SSH

On the personal profile commits are signed without a question, and GitHub over
SSH asks in Bitwarden. Three keys, each with one job:

| Key | Job | On GitHub as |
|---|---|---|
| `~/.ssh/evert-signing` | Signs commits, has no passphrase | Signing key |
| SSH key item in Bitwarden, named by `~/.ssh/github-approval.pub` | Logs in to GitHub, asks every time | Authentication key |
| `~/.ssh/id_ed25519` | Opens the homelab hosts | Not at all |

Before running `./setup.sh personal`:

1. In Bitwarden desktop, enable the SSH agent and set "Ask for authorization"
   to Always.
2. Create an SSH key item in Bitwarden, save its public half as
   `~/.ssh/github-approval.pub`, and add it to GitHub as an authentication key.

Repositories that coding agents may push to without a question go over HTTPS
with a fine-grained token limited to them. Log `gh` in with that token, then in
`~/.gitconfig.local` make `gh` the credential helper and rewrite each
repository's address:

```
[credential "https://github.com"]
	helper =
	helper = !/opt/homebrew/bin/gh auth git-credential
[url "https://github.com/OWNER/REPO.git"]
	insteadOf = git@github.com:OWNER/REPO.git
```

## After setup

- On the personal profile, add `~/.ssh/evert-signing.pub` to GitHub as a
  signing key. Commits show as unverified until it is registered.
- Add `~/projects` to System Settings, Spotlight, Search Privacy so builds do
  not trigger indexing.
- Put machine-specific settings in `~/.zshrc.local`, `~/.gitconfig.local` or
  `~/.ssh/config.local`, which stay untracked. The personal profile links its
  files to `~/.zshenv.personal`, `~/.zshrc.personal` and
  `~/.ssh/config.personal` instead.

## Layout

| File | Linked to | Notes |
|---|---|---|
| `zshenv` | `~/.zshenv` | PATH and environment for every zsh, including non-interactive shells |
| `zprofile` | `~/.zprofile` | Restores the PATH order after macOS path_helper in login shells |
| `zshrc` | `~/.zshrc` | Interactive shell: Oh My Zsh, history, completion, prompt |
| `aliases` | `~/.aliases` | Aliases never shadow a standard command |
| `gitconfig` | `~/.gitconfig` | Includes `~/.gitconfig.work`, then `~/.gitconfig.local`, last |
| `gitignore_global` | `~/.gitignore_global` | |
| `gitattributes` | `~/.gitattributes` | |
| `ssh_config` | `~/.ssh/config` | Includes `~/.ssh/config.local` and `~/.ssh/config.personal` first |
| `tmux.conf` | `~/.tmux.conf` | Prefix `ctrl+a`, because herdr has `ctrl+b` |
| `ghostty_config` | `~/.config/ghostty/config` | |
| `init.vim` | `~/.config/nvim/init.vim` | |
| `personal/zshenv` | `~/.zshenv.personal` | Personal profile only: recall searches the personal knowledge base too |
| `personal/zshrc` | `~/.zshrc.personal` | Personal profile only |
| `personal/ssh_config` | `~/.ssh/config.personal` | Personal profile only: homelab hosts, GitHub through Bitwarden's SSH agent |
| `work/zshenv` | `~/.zshenv.work` | Work profile only: Bitwarden SSH agent |
| `work/gitconfig` | `~/.gitconfig.work` | Work profile only: SSH push, no HTTPS credentials |

## Maintenance

```bash
brew bundle --file=Brewfile    # install what is missing
# list what is installed but not listed (work, then personal)
cat Brewfile | brew bundle cleanup --file=-
cat Brewfile personal/Brewfile | brew bundle cleanup --file=-
```

## License

MIT
