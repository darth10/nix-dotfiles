{
  self,
  inputs,
  ...
}: {
  flake.modules.homeManager.shell = {
    pkgs,
    config,
    ...
  }: {
    home = let
      homeModulesDir = (self.settings.getDirs pkgs).homeModules;
    in {
      packages = with pkgs; [
        fzf
      ];

      file = {
        ".config/starship.toml".source = config.lib.file.mkOutOfStoreSymlink "${homeModulesDir}/starship/starship.toml";
      };

      shellAliases = {
        ssh = "kitten ssh";
        manixf = ''manix "" | grep '^# ' | sed 's/^# \(.*\) (.*/\1/;s/ (.*//;s/^# //' | fzf --preview="manix '{}'" | xargs manix'';
        pnoise = "play -n synth pinknoise";
        wnoise = "play -n synth pinknoise";
      };

      sessionVariables = {
        SHOW_AWS_PROMPT = "false";
        ZSH_LLM_CLI_TOOL = "claude";
        ZSH_LLM_CLAUDE_MODEL = "haiku";
      };

      sessionPath = ["${(self.settings.getDirs pkgs).home}/.local/bin"];
    };

    xdg.dataFile."zinit/completions/_zinit".source = "${inputs.zinit}/_zinit";

    programs = {
      zsh = {
        enable = true;
        dotDir = "${config.xdg.configHome}/zsh";
        enableCompletion = false; # Completion is setup using zinit
        history.path = "${config.xdg.dataHome}/zsh/zsh_history";
        # zprof.enable = true;

        initContent = ''
          [[ $TERM = "tramp" ]] && unsetopt zle && PS1='$ ' && return
          [[ $TERM = "dumb" ]] && unset zle_bracketed_paste && unsetopt zle && PS1='$ '

          if [[ $OSTYPE == 'darwin'* ]] && [ -f /opt/homebrew/bin/brew ]; then
              eval "$(/opt/homebrew/bin/brew shellenv)"
          elif [[ $OSTYPE == 'linux-gnu' ]] && [ -f /home/linuxbrew/.linuxbrew/bin/brew ]; then
              eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
          fi
          if command -v brew &> /dev/null ; then
              FPATH="$(brew --prefix)/share/zsh/site-functions:''${FPATH}"
          fi

          declare -A ZINIT
          ZINIT[HOME_DIR]="${config.xdg.dataHome}/zinit"
          source ${inputs.zinit}/zinit.zsh

          zi snippet OMZP::sudo
          zi snippet OMZP::aws
          zi snippet OMZP::kubectl
          zi snippet OMZP::kubectx
          zi ice blockf as"completion"; zi snippet OMZP::lein/_lein

          ZVM_INIT_MODE=sourcing

          zi depth"1" for \
              light-mode zdharma-continuum/fast-syntax-highlighting \
              light-mode jeffreytse/zsh-vi-mode \
              light-mode sgpthomas/zsh-up-dir \
              light-mode momo-lab/zsh-smartinput \
              light-mode redxtech/zsh-show-path \
              light-mode davidde/git \
              light-mode Bhupesh-V/ugit \
              light-mode zshzoo/macos

          zi depth"1" wait lucid for \
              light-mode Aloxaf/fzf-tab \
              light-mode Freed-Wu/zsh-help \
              light-mode zlsun/solarized-man \
              light-mode MichaelAquilina/zsh-you-should-use \
              light-mode reegnz/jq-zsh-plugin

          zi depth"1" wait"1" lucid blockf for \
              atload"zicompinit; zicdreplay;\
                     command -v bb &> /dev/null && source <(bb org.babashka.cli/completions snippet --shell zsh); \
                     command -v docker &> /dev/null && source <(docker completion zsh); \
                     command -v mise &> /dev/null && source <(mise completion zsh)" \
              light-mode zsh-users/zsh-completions

          zi ice wait lucid atload'bindkey "^G" llm_suggest; bindkey "^E" llm_explain'
          zi light championswimmer/zsh-llm-assist

          ZVM_INSERT_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BEAM
          ZVM_NORMAL_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BLOCK
          ZVM_VISUAL_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BLOCK
          ZVM_VISUAL_LINE_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BLOCK
          ZVM_OPPEND_MODE_CURSOR=$ZVM_CURSOR_BLINKING_BLOCK

          zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
          zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
          zstyle ':completion:*' menu no
          zstyle ':completion:*:(ssh|scp|sftp|rsh|rsync):hosts' hosts 'reply=(''${=''${''${(f)"$(cat {/etc/ssh_,~/.ssh/known_}hosts(|2)(N) /dev/null)"}%% [# ]*}//,/ })'
          zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
          zstyle ':fzf-tab:*' use-fzf-default-opts yes

          source <(${pkgs.fzf}/bin/fzf --zsh)
          export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS"\
          " --color=bg+:#073642,bg:#002b36,spinner:#2aa198,hl:#268bd2"\
          " --color=fg:#839496,header:#268bd2,info:#b58900,pointer:#2aa198"\
          " --color=marker:#2aa198,fg+:#eee8d5,prompt:#b58900,hl+:#268bd2"

          [ ! -f $XDG_CACHE_HOME/fsh/current_theme.zsh ] && fast-theme sv-plant
        '';
      };

      starship.enable = true;
      yazi.enable = true;

      zoxide = {
        enable = true;
        options = ["--cmd" "cd"];
      };

      bat = {
        enable = true;
        config = {
          theme = "Solarized (dark)";
        };
      };

      eza = {
        enable = true;
        icons = "auto";
      };

      readline = {
        enable = true;
        extraConfig = ''
          set editing-mode vi
        '';
      };

      atuin = {
        enable = true;
        flags = ["--disable-up-arrow"];

        settings = {
          enter_accept = false;
          inline_height = 15;
          style = "compact";
          keymap_mode = "vim-insert";
          logs.dir = "${config.xdg.dataHome}/atuin/logs";
        };
      };

      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
  };
}
