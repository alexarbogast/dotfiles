{ pkgs, lib, ... }:

{
  targets.genericLinux.enable = true;

  targets.genericLinux.gpu.nvidia = {
    enable = true;
    version = "620.73.04";
    sha256 = "sha256-tfLi1dqENbMlOTBAFbib9+si/grsjNaQW3puip+bjxs=";
  };

  programs.alacritty = {
    enable = true;
    package = lib.mkForce pkgs.alacritty;
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      logo.source = "ubuntu_old";
      modules = [
        "title"
        "separator"
        "os"
        "host"
        "kernel"
        "uptime"
        "packages"
        "shell"
        "display"
        "de"
        "wm"
        "wmtheme"
        "theme"
        "icons"
        "font"
        "cursor"
        "terminal"
        "terminalfont"
        "cpu"
        "gpu"
        "memory"
        "swap"
        "disk"
        "localip"
        "battery"
        "poweradapter"
        "locale"
        "break"
        "colors"
      ];
    };
  };

  programs.texlive = {
    enable = true;
    extraPackages = tpkgs: {
      inherit (tpkgs) scheme-full;
    };
  };

  dconf.settings = {
    "org/gnome/settings-daemon/plugins/media-keys" = {
      terminal = [ "" ];
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/alacritty/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/alacritty" = {
      name = "Alacritty";
      command = "${pkgs.alacritty}/bin/alacritty";
      binding = "<Primary><Alt>t";
    };
  };
}
