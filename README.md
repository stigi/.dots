# .dots

My dotfiles for macOS and [zsh](https://www.zsh.org). [chezmoi](https://www.chezmoi.io) manages them.

## Installation

On a new Mac:

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply stigi/.dots
```

chezmoi asks for the git author name and email, and if the Mac is a Pitch work machine. Then it does these steps:

1. It installs [Homebrew](https://brew.sh) and the packages that the dotfiles use. This includes the apps Secretive, Tinycast and [Xcodes](https://www.xcodes.app). Homebrew adopts an app that you installed by hand.
2. It writes the files into the home directory.
3. It installs the vim plugins and [Claude Code](https://claude.com/claude-code).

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
- The Homebrew, Secretive, asdf and Keychain parts are skipped. Give an empty signing key if the machine has no signing key.
- git uses `gh` as the credential helper for GitHub. Run `gh auth login` first.

On all machines, `~/.gitconfig` includes `~/.gitconfig.local` last. Put the settings for one machine there, for example `safe.directory`. chezmoi does not manage this file.

## SSH keys

[Secretive](https://github.com/maxgoedjen/secretive) keeps the SSH keys in the Secure Enclave. chezmoi installs it. `~/.zshenv` sets `SSH_AUTH_SOCK` to the Secretive agent, thus `ssh` and git signatures use it.

A key cannot leave the Mac on which you made it. On a new Mac, do these steps:

1. Open Secretive and let it install its agent.
2. Make the keys. The configs use these key names:

   | Key name | Use |
   |---|---|
   | `github` | Login to GitHub. |
   | `github-signing` | Signs commits and tags. Give `~/.ssh/secretive/github-signing.pub` as the signing key when chezmoi asks. |
   | `git.ullrich.is` | Login to the Forgejo server. |
   | `git.ullrich.is-signing` | Signs commits and tags in repositories with a `git.ullrich.is` remote. |

   A Pitch work machine also needs a key with the name `pitch-signing`, and a key with the comment `<work email> - Github` for the GitHub account for work.
3. Run `script/link-secretive-keys.sh`. It links each public key to `~/.ssh/secretive/<key name>.pub`. If a key has a custom comment in Secretive, the link gets the comment as its name.
4. Add the public keys to the hosts, to GitHub and to Forgejo. Add each signing key as a signing key.
5. Run `chezmoi apply`. It writes `~/.gitconfig-git.ullrich.is` only if the link for `git.ullrich.is-signing` exists.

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
| `home/.chezmoiignore` | The files that only a Pitch work machine gets. |
| `script/install-android.sh` | Optional Android setup. Run it manually. |
| `script/link-secretive-keys.sh` | Links the Secretive public keys into `~/.ssh/secretive`. Run it manually. |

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
