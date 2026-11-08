# Personal MacBook. Everything this machine gets is declared here; nothing is
# enabled anywhere else. `my.macos.*` is nix-darwin level, the rest is Home
# Manager level (aliased, see ../../modules/home.nix).
{
  pkgs,
  config,
  user,
  ...
}: {
  my.macos = {
    nix.enable = true;

    defaults = {
      enable = true;
      browser = "arc";
      dock.persistentApps = [
        "/Applications/Microsoft Outlook.app"
        "/Applications/Obsidian.app"
        "/Users/${user}/Applications/Home Manager Apps/WezTerm.app"
        "/Users/${user}/Applications/Home Manager Apps/VSCodium.app"
        "/Applications/WhatsApp.app"
        "/Applications/Slack.app"
        "/Applications/Raycast.app"
      ];
      dock.persistentOthers = [
        "/Users/${user}/Desktop"
        "/Users/${user}/Downloads"
      ];
    };

    homebrew = {
      enable = true;
      casks = [
        # Communication
        "whatsapp"
        "telegram-desktop"
        "slack"
        "zoom"
        # Productivity
        "raycast"
        "rectangle"
        "obsidian"
        "kiro-cli"
      ];
    };

    hammerspoon = {
      enable = true;
      config = ''
        hs.hotkey.bind({ "cmd" }, "@", function()
        local screen = hs.mouse.getCurrentScreen()
        local nextScreen = screen:next()
        local rect = nextScreen:fullFrame()
        local center = hs.geometry.rectMidPoint(rect)

        -- Move mouse and click to change focus
        hs.mouse.setAbsolutePosition(center)
        hs.eventtap.leftClick(center)
        end)
      '';
    };
  };

  environment.systemPackages = with pkgs; [
    ssm-session-manager-plugin
  ];

  my.shell = {
    zsh = {
      enable = true;
      completions = ["bun" "terraform" "python" "aws" "uv"];
      shellAliases.shell = "docker compose run --rm shell";
      initContent = ''
        . /Users/chenow/secrets/load-secrets.sh
      '';
    };
    direnv.enable = true;
    tools.enable = true;
    television.enable = true;
    wezterm.enable = true;
  };

  my.dev = {
    git = {
      enable = true;
      profile = {
        name = "Antoine Chéneau";
        email = "antoine.cheneau@outlook.com";
      };
    };
    github.enable = true;
    ssh.enable = true;
    docker.enable = true;

    dotfiles = {
      enable = true;
      git-url = "git@github.com:chenow/dotfiles.git";
      dir-path = "${config.home.homeDirectory}/git/dotfiles";
    };

    aws = {
      enable = true;
      extraConfig = {
        "profile galipet" = {
          region = "eu-west-3";
          output = "json";
          login_session = "arn:aws:iam::437064342433:user/antoine.cheneau@outlook.com";
        };
      };
      accounts = [
        {
          name = "galipet-personal";
          accountId = "318361291054";
          region = "eu-west-1";
        }
        {
          name = "personal-management";
          accountId = "901512092184";
          region = "eu-west-1";
        }
      ];
    };
  };

  my.editors.vscodium = {
    enable = true;
    extraSettings."geminicodeassist.project" = "trendy-spots";
  };

  my.ai = {
    agents.enable = true;
  };

  my.kiro.enable = true;

  home.packages = with pkgs; [
    python3
    stripe-cli
    marp-cli
    bun
    uv
  ];

  home.sessionVariables = {
    DRIVE = "/Users/${user}/Library/Mobile Documents/com~apple~CloudDocs";
  };
}
