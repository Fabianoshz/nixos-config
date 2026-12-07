{ pkgs, ... }:
{
  environment = {
    systemPackages = [
      pkgs.appimage-run
      pkgs.kdePackages.xdg-desktop-portal-kde
      pkgs.python3
      pkgs.vim
      pkgs.wget

      (pkgs.callPackage ../../../pkgs/RetroLauncher { })
      (pkgs.callPackage ../../../pkgs/SymphonyRecomp { })
      pkgs.starship-sf64
      (pkgs.callPackage ../../../pkgs/dw3-definitive { })

      (pkgs.makeDesktopItem {
        name = "return-to-gaming-mode";
        desktopName = "Switch to Gaming Mode";
        comment = "Switch back to the Steam gamescope session";
        exec = "${pkgs.jovianPackages.steamos-manager}/bin/steamosctl switch-to-game-mode";
        icon = "input-gaming";
        categories = [ "Game" ];
        terminal = false;
      })
    ];
  };
}
