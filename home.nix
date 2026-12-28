{ pkgs, inputs, ... }:

{
  home.username = "septanto";
  home.homeDirectory = "/home/septanto";

  # This value determines the Home Manager release compatible with
  # your config. Do not change unless you know what you're doing.
  home.stateVersion = "27.05";

  # Let Home Manager manage itself
  programs.home-manager.enable = true;

  programs.firefox = {
    enable = true;
    package = pkgs.firefox-devedition;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "septanto";
        email = "s.s.adi.nugroho@gmail.com";
      };
    };
    signing = {
      key = "/home/septanto/.ssh/id_ed25519.pub";
      signByDefault = true;
      format = "ssh";
    };

  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;

    # optional but nice: persistent history
    history = {
      size = 10000;
      save = 10000;
      ignoreDups = true;
      share = true;
    };

    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
    ];

    initContent = ''
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

      # Update terminal title via OSC 2 when kitty shell integration is not active
      # (e.g., inside herdr-app or nested shells).
      if [[ -t 1 && -z "''${precmd_functions[(r)_ksi_deferred_init]-}" && -z "''${precmd_functions[(r)_ksi_precmd]-}" ]]; then
        autoload -Uz add-zsh-hook
        _set_title_precmd() {
          print -rn -- $'\e]2;'"''${(%):-%(4~|…/%3~|%~)}"$'\a'
        }
        _set_title_preexec() {
          print -rn -- $'\e]2;'"''${(V)1}"$'\a'
        }
        add-zsh-hook precmd _set_title_precmd
        add-zsh-hook preexec _set_title_preexec
      fi
    '';
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  home.packages = with pkgs; [
    bibata-cursors
    bruno
    btop
    candy-icons
    clang
    clang-tools
    fzf
    gh
    go_latest
    herdr-desktop
    herdr-core
    jq
    lldb
    lxappearance
    nautilus
    neovim
    nodejs_latest
    nixd
    opencode
    pi-coding-agent
    qimgv
    ripgrep
    sqlit-tui
    tailscale
    tree-sitter
    wl-clipboard
    visidata
    yazi

    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-hub
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
    (callPackage ./pkgs/quiet-md.nix { })
  ];

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/pdf" = [ "okularApplication_pdf.desktop" ];
      "text/markdown" = [ "com.s1dashu.quietmd.desktop" ];
      "text/x-markdown" = [ "com.s1dashu.quietmd.desktop" ];
      "x-scheme-handler/quietmd" = [ "com.s1dashu.quietmd.desktop" ];
    };
    associations.added = {
      "application/pdf" = [ "firefox-devedition.desktop" ];
    };
  };
  xdg.configFile."mimeapps.list".force = true;

  gtk = {
    enable = true;
    iconTheme = {
      name = "candy-icons";
      package = pkgs.candy-icons;
    };
    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
  };

  # pi coding agent keybindings
  home.file.".pi/agent/keybindings.json".source = ./dotfiles/pi/keybindings.json;

  xdg.configFile."kitty" = {
    source = ./dotfiles/kitty;
    recursive = true;
  };
  xdg.configFile."niri" = {
    source = ./dotfiles/niri;
    recursive = true;
  };
  xdg.configFile."nvim" = {
    source = ./dotfiles/nvim;
    recursive = true;
  };
  xdg.configFile."noctalia" = {
    source = ./dotfiles/noctalia;
    recursive = true;
  };
}
