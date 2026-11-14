# dotfiles

Hyprland, Quickshell, Ghostty, zsh, Neovim. Arch first, NixOS still supported.

![Desktop](assets/screenshot-1.png)

## Arch

See [`arch.md`](arch.md), then:

```sh
git clone https://github.com/Leabua/dotfiles.git ~/dotfiles
cd ~/dotfiles
mkdir -p ~/.pi/agent ~/.claude/skills   # keeps pi and Claude runtime state out of the repo
stow zsh ghostty herdr herdr-app claude pi agents hypr quickshell matugen wallpapers nvim
stow -d agents/.agents -t ~/.claude/skills skills   # same skills for Claude Code
```

## Agents (pi, Claude Code, herdr)

- Skills live in `agents/.agents/skills`. pi reads them from `~/.agents/skills` in every project; Claude Code gets one link per skill in `~/.claude/skills`. After adding a skill, rerun the `stow -R -d agents/.agents -t ~/.claude/skills skills` line so Claude sees it (pi picks it up on its own).
- pi: install with `pnpm add -g @earendil-works/pi-coding-agent`. Settings and extensions come from the `pi` package; the `pi-claude-bridge` package listed in settings installs itself on first start. Log in once with `/login`.
- herdr-app: settings, keys, layouts, themes, and the `t3-*` and `vimnav` mods come from the `herdr-app` package. Enable the config check once per clone: `git config core.hooksPath .githooks`.

## NixOS

```sh
cp /etc/nixos/hardware-configuration.nix ~/dotfiles/nixos/
sudo nixos-rebuild switch --flake ~/dotfiles/nixos#nixos
```

Check the username, hostname, and mounts in [`configuration.nix`](nixos/configuration.nix) first. More in [`nixos/README.md`](nixos/README.md).

## Packages

Stow packages: `agents` `alacritty` `bash` `btop` `claude` `fastfetch` `ghostty` `herdr` `herdr-app` `hypr` `matugen` `niri` `nvim` `pi` `quickshell` `satty` `tmux` `wallpapers` `zed` `zsh`

Not stowed: `nixos`, `scripts` (on `PATH` via zsh), `assets`.
