{ ... }:

{
  flake.modules.darwin.zsh =
    { username, lib, ... }:
    {
      programs.zsh.enable = true;
      home-manager.users.${username}.programs.zsh.initContent = lib.mkAfter ''
        # Readily dev-stack terminal title. Keeps the color cue in the Ghostty
        # tab even after the prompt scrolls off. Registered after oh-my-zsh's
        # title hook (this initContent is sourced later), so it overrides only
        # inside a Readily checkout and leaves omz's normal cwd title elsewhere.
        _readily_title_precmd() {
          local dir=$PWD envf=
          while true; do
            if [[ -r $dir/.devcontainer/.env ]]; then envf=$dir/.devcontainer/.env; break; fi
            [[ $dir == / ]] && break
            dir=''${dir:h}
          done
          [[ -n $envf ]] || return

          local color= port= line
          while IFS= read -r line; do
            case $line in
              READILY_COLOR=*) color=''${line#READILY_COLOR=} ;;
              POSTGRES_PORT=*) port=''${line#POSTGRES_PORT=} ;;
            esac
          done < $envf
          [[ -n $color ]] || return

          local dot
          case $color in
            blue)          dot=$'\U1F7E6' ;;
            green)         dot=$'\U1F7E9' ;;
            orange)        dot=$'\U1F7E7' ;;
            red)           dot=$'\U1F7E5' ;;
            yellow)        dot=$'\U1F7E8' ;;
            purple|violet) dot=$'\U1F7EA' ;;
            *)             dot=$'\U2B1B' ;;
          esac
          print -rn -- $'\e]0;'"''${dot} ''${(U)color}''${port:+ :$port} · ''${dir:t}"$'\a'
        }
        autoload -Uz add-zsh-hook
        add-zsh-hook precmd _readily_title_precmd

        # --- CLIProxyAPI (brew service on :8317, config /opt/homebrew/etc/cliproxyapi.conf) ---
        # claudex = Claude Code routed through the local proxy (Claude + Codex OAuth accounts).
        # Pick a model with `claudex --model <id>`; list ids with `cpa-models`.
        claudex() {
          local key
          key=$(<~/.cli-proxy-api/api-key) || { print -u2 "claudex: missing ~/.cli-proxy-api/api-key"; return 1; }
          ANTHROPIC_BASE_URL=http://127.0.0.1:8317 \
          ANTHROPIC_AUTH_TOKEN=$key \
          CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1 \
          API_TIMEOUT_MS=600000 \
          command claude "$@"
        }
        cpa-models() {
          curl -s -H "Authorization: Bearer $(<~/.cli-proxy-api/api-key)" http://127.0.0.1:8317/v1/models | jq -r '.data[].id'
        }
        # cpa-login claude | codex  (re-auth a provider; opens the browser)
        cpa-login() {
          /opt/homebrew/opt/cliproxyapi/bin/cliproxyapi -config /opt/homebrew/etc/cliproxyapi.conf "-$1-login"
        }
      '';
    };

  flake.modules.home.shell =
    { pkgs, lib, ... }:
    {
      home.file.".p10k.zsh".source = ./p10k.zsh;

      # Non-login terminals and remote commands also need the Nix profile.
      programs.zsh.envExtra = lib.mkIf pkgs.stdenv.isLinux ''
        if [[ -r /etc/profile.d/nix.sh ]]; then
          source /etc/profile.d/nix.sh
        fi
        if [[ -r /usr/share/omarchy/default/bash/env-bootstrap ]]; then
          source /usr/share/omarchy/default/bash/env-bootstrap
        fi
      '';

      programs.zsh = {
        enable = true;

        oh-my-zsh = {
          enable = true;
          plugins = [ "git" ];
          theme = "";
        };

        plugins = [
          {
            name = "powerlevel10k";
            src = pkgs.zsh-powerlevel10k;
            file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
          }
        ];

        shellAliases = {
          grep = "rg --color=auto";
          find = "fd --color=auto";
          c = if pkgs.stdenv.isDarwin then "claude" else "opencode --auto";
        };

        initContent = ''
          unset NO_COLOR
          export CLICOLOR=1
          export COLORTERM=truecolor
          [[ -t 0 ]] && export GPG_TTY="$(tty)"
          if [[ -r /usr/share/omarchy/default/bash/envs ]]; then
            source /usr/share/omarchy/default/bash/envs
          fi
          [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

        '';
      };
    };
}
