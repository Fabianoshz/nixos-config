{ lib, inputs, pkgs, ... }:
let
  general = builtins.fromJSON (builtins.readFile ../../../../sensitive/general.json);
in
{
  programs.firefox = {
    enable = true;
    nativeMessagingHosts = [ pkgs.kdePackages.plasma-browser-integration ];
    policies."3rdparty".Extensions."uBlock0@raymondhill.net" =
      let
        unifiUpgradeModal = ''[data-uic-component="Modal.Overlay"]:has(video[src*="networkServerUpgrade"])'';
      in
      {
        userSettings = [ [ "userFiltersTrusted" "true" ] ];
        toOverwrite.filters = [
          "unifi-controller.${general.domain}##${unifiUpgradeModal}"
          "unifi-controller.${general.domain}##+js(trusted-click-element, ${unifiUpgradeModal} [data-uic-component=\"ButtonInline\"])"
        ];
      };
    profiles.main = {
      id = 0;

      containersForce = true;
      containers = {
        personal = { id = 1; color = "blue"; icon = "fingerprint"; };
        work = { id = 2; color = "orange"; icon = "briefcase"; };
      };

      extensions = {
        packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
          consent-o-matic
          keepassxc-browser
          new-tab-override
          sponsorblock
          steam-database
          ublock-origin
        ];
      };

      settings = {
        "browser.ml.chat.enabled" = false;
        "browser.ml.chat.menu" = false;
        "browser.ml.chat.page" = false;
        "browser.ml.chat.sidebar" = false;
        "browser.ml.enable" = false;
        "browser.ml.linkPreview.enabled" = false;
        "browser.newtabpage.pinned" = "";
        "browser.startup.page" = 3;
        "browser.tabs.groups.smart.enabled" = false;
        "browser.tabs.groups.smart.userEnabled" = false;
        "browser.toolbars.bookmarks.visibility" = "never";
        "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";
        "extensions.autoDisableScopes" = 0;
        "identity.fxaccounts.account.device.name" = "GipsyDanger";
        "media.videocontrols.picture-in-picture.enabled" = false;
        "pdfjs.enableAltTextModelDownload" = false;
        "pdfjs.enableGuessAltText" = false;
        "privacy.userContext.enabled" = true;
        "privacy.userContext.ui.enabled" = true;
        "widget.use-xdg-desktop-portal.file-picker" = 1;
      };

      search = {
        force = true;
        default = "searx";
        order = [ "searx" "google" ];
        engines = {
          "searx" = {
            urls = [{ template = "https://searx.${general.domain}/?q={searchTerms}"; }];
            icon = "https://searx.${general.domain}/static/themes/simple/img/favicon.png";
            updateInterval = 24 * 60 * 60 * 1000; # every day
          };
        };
      };
    };
  };
}
