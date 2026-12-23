# daren-nix

One flake for macOS and Linux. Both use the [shared developer packages](modules/dev/packages.nix). Macs use nix-darwin with Home Manager. Linux uses standalone Home Manager and leaves the desktop, login shell, Git identity, signing keys and SSH config alone.

All Macs get the stable Rex and T3 Code apps via Homebrew. Linux gets the T3 Code desktop app (`t3-code`) and the official Rex server CLI (`rex`). The profile does not start a Rex listener or configure remote access. Update Rex with `nix flake update rex`. To update T3 Code on Linux, change the version and x86-64 AppImage checksum in [t3-code.nix](modules/dev/t3-code.nix).

## Omarchy and other x86-64 Linux machines

The [Linux profile](modules/hosts/linux.nix) assumes user `daren` with home `/home/daren`. Check with `id -un`, `echo "$HOME"` and `uname -m`. Adjust the profile first if needed.

If Nix is missing, install it and open a fresh login session.

```sh
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

From a checkout of this repo, run as the login user without sudo. Building lets you review the result before activation.

```sh
cd ~/daren-nix
nix build .#homeConfigurations.daren-x86_64-linux.activationPackage
./result/activate
. "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
command -v node pnpm uv gh
```

Home Manager configures Zsh with Oh My Zsh, Powerlevel10k, Atuin, zoxide, direnv and the shared listing aliases. To make Zsh the login shell on Omarchy, use the system binary so login keeps working independently of the Nix profile.

```sh
sudo pacman -S --needed zsh
chsh -s /usr/bin/zsh
```

Log out and back in to refresh the desktop environment. Bash stays available. To use the same listing aliases in Bash, add this line at the end of `~/.bashrc`.

```bash
[[ -r "$HOME/.config/daren-nix/aliases.bash" ]] && source "$HOME/.config/daren-nix/aliases.bash"
```

For later changes, run `home-manager switch --flake .#daren-x86_64-linux` in this repo. If a new shell lacks PNPM_HOME, source the same session script in your login profile. Existing Omarchy packages stay installed. Use `type -a node` to see which version your shell prefers.

## Quickstart (new Mac)

```sh
# 1. Command Line Tools (provides git)
xcode-select --install

# 2. Determinate Nix, then open a new terminal so `nix` is on PATH
curl -fsSL https://install.determinate.systems/nix | sh -s -- install

# 3. Clone this repo
git clone https://github.com/darentanrw/daren-nix.git ~/daren-nix
cd ~/daren-nix

# 4. First apply (pick a host below; prompts for sudo)
nix develop -c apply-nix-darwin-configuration daren-work-aarch64-darwin
```

| Host                          | Machine                                          |
| ----------------------------- | ------------------------------------------------ |
| `daren-aarch64-darwin`        | Personal (the default when no host is passed)    |
| `daren-work-aarch64-darwin`   | Work: adds work Homebrew packages and Dock setup |
| `readily-work-aarch64-darwin` | Work config for the `readily` user, plus Office, AWS VPN, Claude and Docker; no Telegram or Spotify in the Dock |

Hosts are tied to the macOS account name (`whoami`). To add a work Mac with a different user, add another `mkMac` entry in [darwin.nix](modules/hosts/darwin.nix).

Open a new terminal after the first apply to pick up the managed shell. After that:

- Run `direnv allow` once in `~/daren-nix`. From then on `apply-nix-darwin-configuration <host>` is on PATH inside the repo, so `nix develop` isn't needed.
- Run `gh auth login` to sign in to GitHub.

If activation stops with `Unexpected files in /etc`, move the listed files aside and apply again:

```sh
sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin
```

## File Structure

```text
.
├── flake.nix          # Flake inputs and top-level module loading
├── flake.lock         # Locked dependency versions
├── modules/
│   ├── core.nix       # Shared core config
│   ├── hosts/         # Mac hosts and standalone Linux profile
│   ├── system/        # macOS system, Homebrew, and Determinate setup
│   ├── users/         # User account and Home Manager config
│   ├── dev/           # Shared developer packages and Mac Git settings
│   ├── shell/         # Shell setup: zsh, direnv, atuin, zoxide, prompt
│   └── network/       # Network-related config such as SSH
└── result             # Local build output symlink, when present
```

## Notes

The flake imports the `modules/` tree with `import-tree`, so new module files can be added under the right folder and picked up by the flake structure.
