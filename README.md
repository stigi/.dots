# .dots

My dotfiles for macOS and [zsh](https://www.zsh.org). [chezmoi](https://www.chezmoi.io) manages them.

## Installation

On a new Mac:

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply stigi/.dots
```

chezmoi asks for the git author name and email, if the Mac is a Pitch work machine, if it uses the Forgejo server, and the name of the Mac. Press Enter to keep the current name. Then it does these steps:

1. It installs [Homebrew](https://brew.sh) and the packages that the dotfiles use. This includes the apps [Ice](https://icemenubar.app), [Secretive](https://secretive.dev), [Tinycast](https://tinycast.dev) and [Xcodes](https://www.xcodes.app). Homebrew adopts an app that you installed by hand.
2. It writes the files into the home directory.
3. It installs the vim plugins and [Claude Code](https://claude.com/claude-code).
4. It guides you through the Secretive keys. See [SSH keys](#ssh-keys).
5. It renames the Mac, if the name changed, and turns on Touch ID for sudo, also in tmux. Both need sudo.
6. It writes the macOS settings: the fastest key repeat and the shortest delay until repeat, keyboard navigation, a hidden, magnifying Dock without shortcuts, and no Caps Lock. Log out and in again to use the key repeat.

To change an answer later, for example the name of the Mac, run `chezmoi init --prompt`, then `chezmoi apply`.

After that, do these steps by hand:

- Open Xcodes and install Xcode. Xcode needs your Apple ID.
- Install [Rex](https://www.superlogical.com) from its beta invite link. It has no Homebrew package.

On a Debian or Ubuntu server, install chezmoi into `~/.local/bin`, then look at the changes before you apply them:

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init stigi/.dots
chezmoi diff
chezmoi apply
```

On Linux, these differences apply:

- chezmoi installs the packages with apt, and only the missing ones. apt needs sudo. If apt fails, `chezmoi apply` continues and shows a warning.
- apt has no package for starship, z and interactive-rebase-tool. Install them by hand if you need them. Git uses interactive-rebase-tool only if it is on the `PATH` when chezmoi writes `~/.gitconfig`.
- The Homebrew, Secretive, asdf and Keychain parts, Claude Code, the computer name and the macOS settings are skipped. chezmoi does not ask about Forgejo or the computer name. Give an empty signing key if the machine has no signing key.
- git uses `gh` as the credential helper for GitHub. Run `gh auth login` first.

On all machines, `~/.gitconfig` includes `~/.gitconfig.local` last. Put the settings for one machine there, for example `safe.directory`. chezmoi does not manage this file.

## SSH keys

[Secretive](https://github.com/maxgoedjen/secretive) keeps the SSH keys in the Secure Enclave. chezmoi installs it. `~/.zshenv` sets `SSH_AUTH_SOCK` to the Secretive agent, thus `ssh` and git signatures use it.

A key cannot leave the Mac on which you made it, and only the Secretive app can make a key. `chezmoi apply` guides you through the keys in a terminal. For each key that is missing, it tells you what to make in Secretive and waits. Then it copies the public key to the clipboard and opens the page where you add the key to GitHub or Forgejo. It remembers the keys that you added in `~/.local/state/dots/secretive-keys-added`, and asks again only if a key changes.

These are the steps that the guide does with you:

1. Open Secretive and let it install its agent.
2. Make the keys. The configs use these key names:

   | Key name | Protection level | Use |
   |---|---|---|
   | `github` | Require Authentication | Login to GitHub. |
   | `github-signing` | Notify | Signs commits and tags. Give `~/.ssh/secretive/github-signing.pub` as the signing key when chezmoi asks. |
   | `git.ullrich.is` | Require Authentication | Login to the Forgejo server. Only if the Mac uses Forgejo. |
   | `git.ullrich.is-signing` | Notify | Signs commits and tags in repositories with a `git.ullrich.is` remote. Only if the Mac uses Forgejo. |

   A Pitch work machine also needs a key with the name `pitch-signing` (Notify), and a key with the comment `<work email> - Github` (Require Authentication) for the GitHub account for work.

   Login keys require Touch ID. Signing keys only notify, so a rebase does not ask for Touch ID for each commit.
3. Run `chezmoi apply`. It runs `script/link-secretive-keys.sh` at the start and again for each new key. The script links each public key to `~/.ssh/secretive/<key name>.pub`, and removes the links of deleted keys. If a key has a custom comment in Secretive, the link gets the comment as its name.
4. Add the public keys to the hosts, to GitHub and to Forgejo. Add each signing key as a signing key.
5. If chezmoi says so, run `chezmoi apply` again. It writes `~/.gitconfig-git.ullrich.is` only if the link for `git.ullrich.is-signing` exists when the apply starts.

`~/.ssh/config` is not in this repository. For a host that uses a Secretive key, it has these lines:

```
IdentityAgent "~/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh"
IdentityFile ~/.ssh/secretive/<key name>.pub
IdentitiesOnly yes
```

## Layout

| Path | Content |
|---|---|
| `home/` | The chezmoi source state. `.chezmoiroot` points to this folder. |
| `home/dot_config/exact_zsh/` | The zsh components. `~/.zshrc` loads them from `~/.config/zsh`. |
| `home/dot_config/nvim/init.lua` | The Neovim config: a file browser (nvim-tree), search (fzf-lua) and language servers (LSP) for the ones that are installed. Neovim downloads the plugins on the first start. Press Space to see the shortcuts. |
| `home/.chezmoiignore` | The files that only a Pitch work machine gets. |
| `script/install-android.sh` | Optional Android setup. Run it manually. |
| `script/link-secretive-keys.sh` | Links the Secretive public keys into `~/.ssh/secretive`. `chezmoi apply` runs it. |
| `home/run_after_40-setup-secretive-keys.sh.tmpl` | The guide through the Secretive keys. |
| `home/run_onchange_after_60-macos-defaults.sh.tmpl` | The macOS settings. Add more `defaults write` lines here. |
| `home/run_onchange_after_61-macos-dock.sh.tmpl` | The Dock settings. A change to this script clears the Dock. |
| `home/run_after_65-disable-caps-lock.sh.tmpl` | Turns off Caps Lock on each connected keyboard. Connect a new keyboard, then run `chezmoi apply`. |

The zsh components load in three steps:

1. `<topic>.env.zsh`: exports and `PATH` changes. `homebrew.env.zsh` loads first.
2. All other `*.zsh` files.
3. `<topic>.completion.zsh`: these load after `compinit`.

## Daily use

```sh
chezmoi edit ~/.zshrc   # edit the source file
chezmoi diff            # show what an apply changes
chezmoi apply           # write the changes into the home directory
chezmoi cd              # open a shell in the source repository
```

## Inspiration & Credits

The first version was based on [holman/dotfiles](https://github.com/holman/dotfiles/) and [robb/.dotfiles](https://github.com/robb/.dotfiles). Thanks!
